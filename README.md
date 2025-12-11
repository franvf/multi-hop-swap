# Swap Tokens - Multi-hop Token Swapping with Uniswap V3

## Documentation

This project implements a complete system for performing token swaps using Uniswap V3, with support for multi-hop routes that allow finding the best swap route between two tokens, even when there is no direct pool between them.

### Key Features

- **Multi-hop Swaps**: The system can find and execute swap routes involving multiple liquidity pools, allowing you to swap any pair of tokens available on Uniswap V3, regardless of whether a direct pool exists between them.

- **Support for exactInput and exactOutput**:

  - **exactInput**: You specify the exact amount of input tokens and receive the maximum possible amount of output tokens.
  - **exactOutput**: You specify the exact amount of tokens you want to receive and the system calculates how many input tokens you need.

- **REST API for calldata generation**: An API has been implemented that returns the calldata needed for a wallet to execute the swap. This allows frontend or mobile applications to simply call the API and get the transaction data ready to sign and send.

- **Optimal route calculation**: The project uses Uniswap's official libraries (`@uniswap/smart-order-router` and `@uniswap/v3-sdk`) to automatically calculate the optimal route for both exactInput and exactOutput swaps, ensuring the best possible price.

- **Multichain architecture**: Although prepared to work on Ethereum mainnet, the project is designed with a modular architecture that allows it to be extended to multiple blockchains. Simply by adding the necessary data to the `getBlockchainProvider` function in `src/utils/web3.ts` and deploying the `MultiHopSwap` contract on different blockchains, the project can become a multichain solution.

### Architecture

The project consists of two main components:

1. **Smart Contract (`MultiHopSwap.sol`)**: Smart contract deployed on the blockchain that executes swaps using the Uniswap V3 router. It handles token transfers, approvals, and execution of multi-hop swaps.

2. **API Backend (Express.js)**: Server that exposes REST endpoints for:
   - Generating calldata to approve tokens before the swap
   - Generating calldata for exactInput swaps
   - Generating calldata for exactOutput swaps
   - Calculating optimal routes using Uniswap libraries

### API Endpoints

- `POST /approve-tokens`: Generates calldata to approve tokens to the MultiHopSwap contract
- `POST /swap-exact-input`: Generates calldata for an exactInput swap
- `POST /swap-exact-output`: Generates calldata for an exactOutput swap

### Technologies Used

- **Foundry**: For smart contract development, compilation, and testing
- **Solidity**: Programming language for smart contracts
- **TypeScript/Node.js**: For the API backend
- **Express.js**: Web framework for the REST API
- **Uniswap V3 SDK**: Official Uniswap libraries for route and pool calculation
- **Ethers.js**: For blockchain interaction

## Usage

### Setup

1. **Install NPM packages**:

   ```shell
   npm install
   ```

2. **Create `.env` file from template**:

   ```shell
   cp .env.template .env
   ```

   Then edit `.env` and fill in the required environment variables (RPC URLs, contract addresses, etc.).

3. **Start the API server**:

   ```shell
   npx ts-node src/api/index.ts
   ```

   The API will be running on port 3000.

4. **Test the API endpoints**:
   You can use tools like Postman, curl, or any HTTP client to call the endpoints:
   - `POST http://localhost:3000/approve-tokens`
   - `POST http://localhost:3000/swap-exact-input`
   - `POST http://localhost:3000/swap-exact-output`

### Build

To compile the smart contracts:

```shell
forge build
```

### Test

To run the smart contract tests:

```shell
forge test -vv --fork-url <your_ethereum_mainnet_rpc_url>
```

### Deploy

To deploy the smart contracts:

```shell
forge script script/MultiHopSwap.s.sol:CounterScMultiHopSwapScriptript --rpc-url <your_rpc_url> --private-key <your_private_key>
```
