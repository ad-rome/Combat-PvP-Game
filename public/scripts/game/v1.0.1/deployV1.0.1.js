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

  // // Arena
  // const Arena = await ethers.getContractFactory("Arena");
  // const arena = await Arena.deploy(managerAddy, gameManagerAddy);

  // await arena.waitForDeployment();
  // const arenaAddy = await arena.getAddress();

  // console.log("Arena deployed to:", arenaAddy);

  // Alpha Gears
  const AlphaGears = await ethers.getContractFactory("AlphaGears");
  const alphaGears = await AlphaGears.deploy(managerAddy, gameManagerAddy);

  await alphaGears.waitForDeployment();
  const alphaGearsAddy = await alphaGears.getAddress();

  console.log("Alpha gears deployed to:", alphaGearsAddy);

  // Alpha Weapons
  const AlphaWeapons = await ethers.getContractFactory("AlphaWeapons");
  const alphaWeapons = await AlphaWeapons.deploy(managerAddy, gameManagerAddy);

  await alphaWeapons.waitForDeployment();
  const alphaWeaponsAddy = await alphaWeapons.getAddress();

  console.log("Alpha weapons deployed to:", alphaWeaponsAddy);

  // Burned Gears
  const BurnedGears = await ethers.getContractFactory("BurnedGears");
  const burnedGears = await BurnedGears.deploy(managerAddy, gameManagerAddy);

  await burnedGears.waitForDeployment();
  const burnedGearsAddy = await burnedGears.getAddress();

  console.log("Burned gears deployed to:", burnedGearsAddy);

  // Burned Weapons
  const BurnedWeapons = await ethers.getContractFactory("BurnedWeapons");
  const burnedWeapons = await BurnedWeapons.deploy(managerAddy, gameManagerAddy);

  await burnedWeapons.waitForDeployment();
  const burnedWeaponsAddy = await burnedWeapons.getAddress();

  console.log("Burned weapons deployed to:", burnedWeaponsAddy);

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // await gameManager.grantRoleByNameBatch("SES_DISTRIBUTOR", [arenaAddy]);
  // console.log("Sestertius distributors granted");
  // await gameManager.grantRoleByNameBatch("SES_TRADER", [arenaAddy]);
  // console.log("Sestertius traders granted");
  // await gameManager.grantRoleByNameBatch("ARENA", [arenaAddy]);
  // console.log("Arena granted");

  // console.log("Waiting for 5s...");
  // await new Promise((resolve) => setTimeout(resolve, 5000));

  // await gameManager.grantRoleByNameBatch("XP_DISTRIBUTOR", [arenaAddy]);
  // console.log("XP distributors granted");
  // await gameManager.grantRoleByNameBatch("WARRIOR_TRADER", [arenaAddy]);
  // console.log("Warrior traders granted");
  await gameManager.grantRoleByNameBatch("WEAPON", [alphaWeaponsAddy, burnedWeaponsAddy]);
  console.log("Weapons granted");
  await gameManager.grantRoleByNameBatch("GEAR", [alphaGearsAddy, burnedGearsAddy]);
  console.log("Gears granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  // Update everywhere
  // await arena.update();
  await alphaGears.update();
  await alphaWeapons.update();
  await burnedGears.update();
  await burnedWeapons.update();
  console.log("Contracts updated");
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
