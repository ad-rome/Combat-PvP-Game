require("@nomicfoundation/hardhat-toolbox");
require("@nomicfoundation/hardhat-verify");

require("dotenv").config();

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.26",
    settings: {
      optimizer: {
        enabled: true,
        runs: 100,
      },
      evmVersion: "paris",
      viaIR: true,
    },
  },

  networks: {
    /* blaze: {
      url: `https://rpc.blaze.soniclabs.com`,
      accounts: [`0x${process.env.PKTEST}`],
      // gasPrice: 5000000000,
    }, */

    sonic: {
      url: "https://rpc.soniclabs.com",
      accounts: [`0x${process.env.PK}`],
    },

    avalanche: {
      url: "https://avalanche-c-chain-rpc.publicnode.com",
      accounts: [`0x${process.env.PK}`],
    },
  },

  etherscan: {
    // Your API key for Etherscan
    // Obtain one at https://etherscan.io/
    // apiKey: process.env.API,
    apiKey: {
      blaze: "",
      sonic: "",
    },
    customChains: [
      {
        network: "blaze",
        chainId: 57054,
        urls: {
          apiURL: "https://api-testnet.sonicscan.org/api",
          browserURL: "https://testnet.sonicscan.org",
        },
      },
      {
        network: "sonic",
        chainId: 146,
        urls: {
          apiURL: "https://api.sonicscan.org/api",
          browserURL: "https://sonicscan.org",
        },
      },
    ],
  },
};
