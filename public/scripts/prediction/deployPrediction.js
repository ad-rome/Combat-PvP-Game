// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const tokenAddy = "";

async function main() {
  const manager = await ethers.getContractAt("Manager", managerAddy);
  const token = await ethers.getContractAt("Token", tokenAddy);

  // Points Accumulator
  const PointsAccumulator = await ethers.getContractFactory("PointsAccumulator");
  const pointsAccumulator = await PointsAccumulator.deploy(managerAddy);

  await pointsAccumulator.waitForDeployment();
  const pointsAccumulatorAddy = await pointsAccumulator.getAddress();

  console.log("Points Accumulator deployed to:", pointsAccumulatorAddy);

  // Prediction
  const Prediction = await ethers.getContractFactory("Prediction");
  const prediction = await Prediction.deploy(managerAddy);

  await prediction.waitForDeployment();
  const predictionAddy = await prediction.getAddress();

  console.log("Prediction deployed to:", predictionAddy);

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Manager setters
  await manager.setContract("PointsAccumulator", pointsAccumulatorAddy);
  console.log("Manager ready");

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Update everywhere
  await prediction.update();
  console.log("Contracts updated");

  // WL predictions
await pointsAccumulator.setCanManage(predictionAddy, true);
console.log("Prediction can manage points");

  // Exclude prediction from fee

  await token.excludeFromFee([predictionAddy]);
  console.log("prediction excluded from fee");

//   // Verifications
//   console.log("Waiting for 30s before verification...");
//   await new Promise((resolve) => setTimeout(resolve, 30000));

//   try {
//     await hre.run("verify:verify", {
//       address: pointsAccumulatorAddy,
//       constructorArguments: [managerAddy],
//       force: true,
//     });
//     console.log("Contract verified on Etherscan");
//   } catch (error) {
//     console.error("Failed to verify contract:", error);
//   }

//   try {
//     await hre.run("verify:verify", {
//       address: predictionAddy,
//       constructorArguments: [managerAddy],
//       force: true,
//     });
//     console.log("Contract verified on Etherscan");
//   } catch (error) {
//     console.error("Failed to verify contract:", error);
//   }
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
