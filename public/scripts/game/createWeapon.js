const { ethers } = require("hardhat");

const weaponsAddy = "";
const arenaWeaponsAddy = "";

const wSAddy = "";

async function main() {
  const weapons = await ethers.getContractAt("CommonWeapons", weaponsAddy);
  const arenaWeapons = await ethers.getContractAt("ArenaWeapons", arenaWeaponsAddy);

  //const alphaWeapons = await ethers.getContractAt("AlphaWeapons", alphaWeaponsAddy);
  //const burnedWeapons = await ethers.getContractAt("BurnedWeapons", burnedWeaponsAddy);

  await weapons.createWeapon(ethers.parseEther("350"), ethers.parseEther("6"), 2, 2, "Chipped Blade", 0);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await weapons.addSupply(0, 30);

  await weapons.createWeapon(ethers.parseEther("1400"), ethers.parseEther("9"), 4, 4, "Arena Cutter", 0);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await weapons.addSupply(1, 20);

  await weapons.createWeapon(ethers.parseEther("3500"), ethers.parseEther("12"), 6, 6, "Bloodforged Blade", 0);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await weapons.addSupply(2, 15);

  // ARENA WEAPONS

  await arenaWeapons.createWeapon(0, 0, 8, 7, "Vulture’s Fang", 50);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await arenaWeapons.addSupply(0, 9);

  await arenaWeapons.createWeapon(0, 0, 10, 8, "Executioner’s Edge", 30);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await arenaWeapons.addSupply(1, 5);

  // // BURNED WEAPONS

  // await burnedWeapons.createWeapon(ethers.parseEther("0"), ethers.parseEther("10"), 12, 1, "Burned Blade", 0, burnAddy);
  // console.log("Weapon created");

  // console.log("Waiting for 5s...");
  // await new Promise((resolve) => setTimeout(resolve, 5000));

  // await burnedWeapons.addSupply(0, 5);

  // // WEAPONS V2

  // await weaponsV2.createWeapon(ethers.parseEther("0"), ethers.parseEther("0.1"), 2, 1, "Chipped Blade V2", 0, wSAddy);
  // console.log("Weapon created");

  // console.log("Waiting for 5s...");
  // await new Promise((resolve) => setTimeout(resolve, 5000));

  // await weaponsV2.addSupply(0, 15);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});