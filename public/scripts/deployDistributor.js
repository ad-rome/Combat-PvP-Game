// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const x33 = "";

async function main() {
  const manager = await ethers.getContractAt("Manager", managerAddy);

  // Distributor
  const Distributor = await ethers.getContractFactory("x33Distributor");
  const distributor = await Distributor.deploy(managerAddy, x33);

  await distributor.waitForDeployment();
  const distributorAddy = await distributor.getAddress();

  console.log("Distributor deployed to:", distributorAddy);

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Update everywhere
  await distributor.update();
  console.log("Distributor ready");

//   // Verifications
//   console.log("Waiting for 30s before verification...");
//   await new Promise((resolve) => setTimeout(resolve, 30000));

//   try {
//     await hre.run("verify:verify", {
//       address: distributorAddy,
//       constructorArguments: [managerAddy, xSHADOW],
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