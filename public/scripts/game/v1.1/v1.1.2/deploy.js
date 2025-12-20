// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const gameManagerAddy = "";

const warriorAddy = "";
const nullAddress = "0x0000000000000000000000000000000000000000";

async function main() {
  const gameManager = await ethers.getContractAt("GameManager", gameManagerAddy);

  // Arena
  const Arena = await ethers.getContractFactory("Arena");
  const arena = await Arena.deploy(managerAddy, gameManagerAddy);

  await arena.waitForDeployment();
  const arenaAddy = await arena.getAddress();

  console.log("Arena deployed to:", arenaAddy);

  // Gear
  const Gear = await ethers.getContractFactory("AgilityGears");
  const gear = await Gear.deploy(managerAddy, gameManagerAddy);

  await gear.waitForDeployment();
  const gearAddy = await gear.getAddress();

  console.log("Agility Gear deployed to:", gearAddy);

  // Weapon
  const Weapon = await ethers.getContractFactory("AgilityWeapons");
  const weapon = await Weapon.deploy(managerAddy, gameManagerAddy);

  await weapon.waitForDeployment();
  const weaponAddy = await weapon.getAddress();

  console.log("Agility Weapon deployed to:", weaponAddy);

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
  await gameManager.grantRoleByNameBatch("WEAPON", [weaponAddy]);
  console.log("Weapons granted");
  await gameManager.grantRoleByNameBatch("GEAR", [gearAddy]);
  console.log("Gears granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gameManager.grantRoleByNameBatch("WEAPON_TRADER", [warriorAddy, nullAddress]);
  console.log("Weapon traders granted");
  await gameManager.grantRoleByNameBatch("GEAR_TRADER", [warriorAddy, nullAddress]);
  console.log("Gear traders granted");

  // Update everywhere
  await arena.update();
  await gear.update();
  await weapon.update();
  console.log("Contracts updated");
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});