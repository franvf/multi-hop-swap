import { AlphaRouter, SwapType } from "@uniswap/smart-order-router";
import { CurrencyAmount, Token, TradeType, Percent } from "@uniswap/sdk-core";
import { parseUnits } from "@ethersproject/units";
import { encodeRouteToPath, Pool, Route } from "@uniswap/v3-sdk";
import { Protocol } from "@uniswap/router-sdk";

import IERC20Metadata from "../abis/IERC20Metadata.sol/IERC20Metadata.json";

import { blockchainConnection, getContractInstance } from "./web3";

const ERC20ABI = IERC20Metadata.abi;

const V3_POOL_ABI = [
  "function token0() view returns (address)",
  "function token1() view returns (address)",
  "function fee() view returns (uint24)",
  "function slot0() view returns (uint160 sqrtPriceX96, int24 tick)",
  "function liquidity() view returns (uint128)",
];

export async function findBestRoute(
  tokenInAddress: string,
  tokenOutAddress: string,
  amount: string,
  chainId: number,
  recipient: string,
  tradeType: TradeType
) {
  const provider = await blockchainConnection(chainId);

  const router = new AlphaRouter({ chainId, provider: provider });

  const decimalsIn = await getTokenDecimals(tokenInAddress, chainId);
  const decimalsOut = await getTokenDecimals(tokenOutAddress, chainId);

  const tokenIn = new Token(chainId, tokenInAddress, decimalsIn);
  const tokenOut = new Token(chainId, tokenOutAddress, decimalsOut);

  const amountInParsed = CurrencyAmount.fromRawAmount(
    tokenIn,
    parseUnits(amount, decimalsIn).toString()
  );

  const route = await router.route(
    amountInParsed,
    tokenOut,
    tradeType,
    {
      type: SwapType.SWAP_ROUTER_02,
      recipient: recipient,
      slippageTolerance: new Percent(50, 10_000),
      deadline: Math.floor(Date.now() / 1000) + 60 * 20, // 20 minutes from now
    },
    {
      protocols: [Protocol.V3],
    }
  );

  const amountIn = route?.trade.inputAmount.toExact();

  const poolIdentifiers = route?.route[0].poolIdentifiers;
  const pools = await buildPools(poolIdentifiers!, chainId);

  const path = await buildV3Path(
    pools,
    tokenIn,
    tokenOut,
    tradeType === TradeType.EXACT_OUTPUT
  );
  console.log("path", path);
  return { amountIn, path };
}

async function getTokenDecimals(tokenAddress: string, chainId: number) {
  const tokenContract = await getContractInstance(
    tokenAddress,
    ERC20ABI,
    chainId
  );
  return await tokenContract.decimals();
}

async function buildPools(poolIdentifiers: string[], chainId: number) {
  const pools = [];
  for (const poolIdentifier of poolIdentifiers) {
    const poolContract = await getContractInstance(
      poolIdentifier,
      V3_POOL_ABI,
      chainId
    );

    const token0 = await poolContract.token0();
    const token1 = await poolContract.token1();
    const fee = await poolContract.fee();
    const [sqrtPriceX96, tick] = await poolContract.slot0();
    const liquidity = await poolContract.liquidity();
    const decimalsIn = await getTokenDecimals(token0, chainId);
    const decimalsOut = await getTokenDecimals(token1, chainId);

    const tokenIn = new Token(chainId, token0, decimalsIn);
    const tokenOut = new Token(chainId, token1, decimalsOut);

    const pool = new Pool(
      tokenIn,
      tokenOut,
      fee,
      sqrtPriceX96,
      liquidity,
      tick
    );

    console.log("pool", pool);

    pools.push(pool);
  }
  return pools;
}

async function buildV3Path(
  pools: Pool[],
  tokenIn: Token,
  tokenOut: Token,
  isExactOutput: boolean
) {
  const route = new Route(pools, tokenIn, tokenOut);

  return encodeRouteToPath(route, isExactOutput);
}
