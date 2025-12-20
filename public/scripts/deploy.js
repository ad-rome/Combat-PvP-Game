// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const owner = ""; // FINAL

async function main() {
  // Manager
  const Manager = await ethers.getContractFactory("Manager");
  const manager = await Manager.deploy(owner);

  await manager.waitForDeployment();
  const managerAddy = await manager.getAddress();

  console.log("Manager deployed to:", managerAddy);

  // Staking
  const Staking = await ethers.getContractFactory("StakingV2");
  const staking = await Staking.deploy(managerAddy);

  await staking.waitForDeployment();
  const stakingAddy = await staking.getAddress();

  console.log("Staking deployed to:", stakingAddy);

  // Token
  const Token = await ethers.getContractFactory("Token");
  const token = await Token.deploy(managerAddy);

  await token.waitForDeployment();
  const tokenAddy = await token.getAddress();

  console.log("Token deployed to:", tokenAddy);

  // Burn Token
  const Burn = await ethers.getContractFactory("bToken");
  const burn = await Burn.deploy(managerAddy);

  await burn.waitForDeployment();
  const burnAddy = await burn.getAddress();

  console.log("Burn deployed to:", burnAddy);

  // Pools
  const Pool = await ethers.getContractFactory("Pools");
  const pool = await Pool.deploy(managerAddy);

  await pool.waitForDeployment();
  const poolAddy = await pool.getAddress();

  console.log("Pool deployed to:", poolAddy);

  // Treasury
  const Treasury = await ethers.getContractFactory("Treasury");
  const treasury = await Treasury.deploy(managerAddy);

  await treasury.waitForDeployment();
  const treasuryAddy = await treasury.getAddress();

  console.log("Treasury deployed to:", treasuryAddy);

  // Manager setters
  await manager.setContract("Staking", stakingAddy);
  await manager.setContract("Token", tokenAddy);
  await manager.setContract("Burn", burnAddy);
  await manager.setContract("Pools", poolAddy);
  await manager.setContract("Treasury", treasuryAddy);

  console.log("Manager ready");

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Update everywhere
  await staking.update();
  await token.update();
  await burn.update();
  await pool.update();

  console.log("Contracts updated");

  // // Verifications
  // console.log("Waiting for 30s before verification...");
  // await new Promise((resolve) => setTimeout(resolve, 30000));

  // try {
  //   await hre.run("verify:verify", {
  //     address: stakingAddy,
  //     constructorArguments: [managerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: tokenAddy,
  //     constructorArguments: [managerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: burnAddy,
  //     constructorArguments: [managerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: poolAddy,
  //     constructorArguments: [managerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: lpCreatorAddy,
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
