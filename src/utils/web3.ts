import { ethers } from "ethers";
import { JsonRpcProvider } from "@ethersproject/providers";
import * as dotenv from "dotenv";

dotenv.config();

function getBlockchainProvider(chainId: number) {
  switch (chainId) {
    case 1:
      return process.env.RPC_URL_MAINNET!;
    case 13473:
      return process.env.IMMUTABLE_URL_TESTNET!;
    default:
      return "http://127.0.0.1:8545";
  }
}

export async function blockchainConnection(chainId: number) {
  const providerURL = getBlockchainProvider(chainId);
  return new JsonRpcProvider(providerURL);
}

export async function getContractInstance(
  contractAddress: string,
  contractABI: any,
  chainId: number
) {
  const provider = await blockchainConnection(chainId);

  const contractInstance = new ethers.Contract(
    contractAddress,
    contractABI,
    provider
  );
  return contractInstance;
}
