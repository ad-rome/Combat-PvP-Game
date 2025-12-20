const { ethers } = require("hardhat");

const weaponsAddy = "";
const arenaWeaponsAddy = "";

const gearsAddy = "";

const nullAddress = "0x0000000000000000000000000000000000000000";

async function main() {
  const weapons = await ethers.getContractAt("CommonWeapons", weaponsAddy);
  const arenaWeapons = await ethers.getContractAt("ArenaWeapons", arenaWeaponsAddy);
  const gears = await ethers.getContractAt("CommonGears", gearsAddy);

  await weapons.modifyWeapon(0, ethers.parseEther("350"), ethers.parseEther("6"), 4, 2, "Chipped Blade", 0);
  console.log("Weapon modified");

  await weapons.modifyWeapon(1, ethers.parseEther("700"), ethers.parseEther("9"), 8, 4, "Arena Cutter", 0);
  console.log("Weapon modified");

  await weapons.modifyWeapon(2, ethers.parseEther("1400"), ethers.parseEther("12"), 12, 6, "Bloodforged Blade", 0);
  console.log("Weapon modified");

  // ARENA WEAPONS

  await arenaWeapons.modifyWeapon(0, 0, 0, 14, 7, "Vulture’s Fang", 50);
  await arenaWeapons.modifyWeapon(1, 0, 0, 16, 8, "Executioner’s Edge", 30);
  console.log("Weapons modified");

  // GEARS

  await gears.modifyGear(0, ethers.parseEther("350"), ethers.parseEther("6"), 6, 2, "Splintered Shield", 0);
  console.log("Gear modified");
  await gears.modifyGear(1, ethers.parseEther("700"), ethers.parseEther("9"), 10, 4, "Pit Guard", 0);
  console.log("Gear modified");
  await gears.modifyGear(2, ethers.parseEther("1400"), ethers.parseEther("12"), 14, 6, "Steel Barrier", 0);
  console.log("Gear modified");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});