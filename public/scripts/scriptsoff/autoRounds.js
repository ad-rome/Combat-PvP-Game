const { ethers } = require("ethers");
const ABI = [
  "function catchEndPrice() external",
  "function lastRoundId() view returns (uint256)",
  "function roundDuration() view returns (uint256)",
  "function rounds(uint256) view returns (uint256, uint256, uint256, uint256, uint256, uint256, uint8)",
];

const CONTRACT_ADDRESS = "";
const PK = "";
const provider = new ethers.JsonRpcProvider(
  `https://rpc.soniclabs.com`
);
const wallet = new ethers.Wallet(PK, provider);

const walletSigner = wallet.connect(provider);
const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, walletSigner);

async function execute() {
  try {
    const tx = await contract.catchEndPrice();
    console.log(`Transaction sent for ${wallet.address}. Hash: ${tx.hash}`);
    const receipt = await tx.wait();
    console.log(
      `Transaction mined for ${wallet.address}. Status: ${receipt.status}`
    );
  } catch (error) {
    console.error(`Error executing tx for ${wallet.address}:`, error);
  }
}

async function main() {
  try {
    const roundId = await contract.lastRoundId();
    console.log("Last round id:", roundId);

    const round = await contract.rounds(roundId);
    console.log("Round:", round);
    const roundEndsAt = Number(round[3]);
    const currentTime = Math.floor(Date.now() / 1000);

    if (currentTime >= roundEndsAt) {
      console.log("Round ended, starting new one");
      await execute();
      await main();
    } else {
      const timeTowait = roundEndsAt - currentTime;
      console.log("Waiting for", timeTowait, "seconds");
      await new Promise((resolve) => setTimeout(resolve, timeTowait * 1000));
      await main();
    }
  } catch (error) {
    console.error(`Error executing tx:`, error);
    console.log("Retrying in 10s...");
    await new Promise((resolve) => setTimeout(resolve, 10000));
    await main();
  }
}

main().catch((error) => {
  console.error("An error occurred:", error);
});
