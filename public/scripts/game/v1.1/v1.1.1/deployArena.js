// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const gameManagerAddy = "";

async function main() {
  const gameManager = await ethers.getContractAt("GameManager", gameManagerAddy);

  // Arena
  const Arena = await ethers.getContractFactory("Arena");
  const arena = await Arena.deploy(managerAddy, gameManagerAddy);

  await arena.waitForDeployment();
  const arenaAddy = await arena.getAddress();

  console.log("Arena deployed to:", arenaAddy);

  // // Bot Template
  //   const BotTemplate = await ethers.getContractFactory("BotTemplate");
  //   const botTemplate = await BotTemplate.deploy(managerAddy, gameManagerAddy);
  
  //   await botTemplate.waitForDeployment();
  //   const botTemplateAddy = await botTemplate.getAddress();
  
  //   console.log("Bot template deployed to:", botTemplateAddy);

  // console.log("Waiting for 10s...");
  // await new Promise((resolve) => setTimeout(resolve, 10000));

  // await gameManager.setContract("BotTemplate", botTemplateAddy);

  await gameManager.grantRoleByNameBatch("SES_DISTRIBUTOR", [arenaAddy]);
  console.log("Sestertius distributors granted");
  await gameManager.grantRoleByNameBatch("SES_TRADER", [arenaAddy]);
  console.log("Sestertius traders granted");
  await gameManager.grantRoleByNameBatch("ARENA", [arenaAddy]);
  console.log("Arena granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gameManager.grantRoleByNameBatch("XP_DISTRIBUTOR", [arenaAddy]);
  console.log("XP distributors granted");
  await gameManager.grantRoleByNameBatch("WARRIOR_TRADER", [arenaAddy]);
  console.log("Warrior traders granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  // Update everywhere
  await arena.update();
  console.log("Contracts updated");

  // // Verifications
  // console.log("Waiting for 15s before verification...");
  // await new Promise((resolve) => setTimeout(resolve, 15000));

  // try {
  //   await hre.run("verify:verify", {
  //     address: arenaAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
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