import * as dotenv from "dotenv";
import express from "express";
import cors from "cors";

import { ethers } from "ethers";

import IERC20ABI from "../abis/IERC20.sol/IERC20.json";
import MultiHopSwapABI from "../abis/MultiHopSwap.sol/MultiHopSwap.json";
import { findBestRoute } from "../utils/route";
import { TradeType } from "@uniswap/sdk-core";

dotenv.config();
const app = express();

app.use(cors({ origin: "*" }));
app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.listen(3000, () => {
  console.log("Server is running on port 3000");
});

app.post("/approve-tokens", async (req, res) => {
  const { userAddress, tokenInAddress, amountIn } = req.body;

  const multiHopSwapAddress = process.env.MULTIHOP_SWAP_ADDRESS;

  const erc20Interface = new ethers.utils.Interface(IERC20ABI.abi);
  const amountToApprove = ethers.utils.parseUnits(amountIn.toString(), 18);

  const approve = erc20Interface.encodeFunctionData("approve", [
    multiHopSwapAddress,
    amountToApprove,
  ]);

  const txData = {
    to: tokenInAddress,
    from: userAddress,
    value: 0,
    data: approve,
  };

  res.json({ txData });
});

app.post("/swap-exact-input", async (req, res) => {
  const { userAddress, tokenInAddress, tokenOutAddress, amountIn, chainId } =
    req.body;

  const multiHopSwapInterface = new ethers.utils.Interface(MultiHopSwapABI.abi);
  const { path } = await findBestRoute(
    tokenInAddress,
    tokenOutAddress,
    amountIn,
    chainId,
    userAddress,
    TradeType.EXACT_INPUT
  );

  if (!path) {
    return res.status(400).json({ error: "No path found" });
  }

  const amountOutMin = ethers.utils.parseUnits(
    (amountIn * 0.95).toString(),
    18
  );

  const swapExactInput = multiHopSwapInterface.encodeFunctionData(
    "swapExactInputMultihop",
    [tokenInAddress, path, amountIn, amountOutMin]
  );

  const txData = {
    to: process.env.MULTIHOP_SWAP_ADDRESS,
    from: userAddress,
    value: 0,
    data: swapExactInput,
  };

  res.json({ txData });
});

app.post("/swap-exact-output", async (req, res) => {
  const { userAddress, tokenInAddress, tokenOutAddress, amountOut, chainId } =
    req.body;

  const multiHopSwapInterface = new ethers.utils.Interface(MultiHopSwapABI.abi);
  const { amountIn, path } = await findBestRoute(
    tokenInAddress,
    tokenOutAddress,
    amountOut,
    chainId,
    userAddress,
    TradeType.EXACT_OUTPUT
  );

  if (!path) {
    return res.status(400).json({ error: "No path found" });
  }
  const amountInBN = ethers.utils.parseUnits(amountIn!, 18);
  const amountInMax = amountInBN.mul(105).div(100);

  const swapExactInput = multiHopSwapInterface.encodeFunctionData(
    "swapExactOutputMultihop",
    [tokenInAddress, path, amountInMax, amountOut]
  );

  const txData = {
    to: process.env.MULTIHOP_SWAP_ADDRESS,
    from: userAddress,
    value: 0,
    data: swapExactInput,
  };

  res.json({ txData });
});
