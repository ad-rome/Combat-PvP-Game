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

  // Launchpad
  const Launchpad = await ethers.getContractFactory("Launchpad");
  const launchpad = await Launchpad.deploy(managerAddy);

  await launchpad.waitForDeployment();
  const launchpadAddy = await launchpad.getAddress();

  console.log("Launchpad deployed to:", launchpadAddy);

  // Manager setters
  await manager.setContract("Launchpad", launchpadAddy);
  console.log("Manager ready");

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Update everywhere
  await launchpad.update();
  console.log("Contracts updated");

  // Exclude launchpad from fee

  await token.excludeFromFee([launchpadAddy]);
  console.log("LP Creator excluded from fee");

  // // Verifications
  // console.log("Waiting for 30s before verification...");
  // await new Promise((resolve) => setTimeout(resolve, 30000));

  // try {
  //   await hre.run("verify:verify", {
  //     address: launchpadAddy,
  //     constructorArguments: [managerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
