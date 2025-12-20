const { ethers } = require("hardhat");

const agilityWeaponsAddy = "";
const agilityGearsAddy = "";

const wS = "0x039e2fB66102314Ce7b64Ce5Ce3E5183bc94aD38";

async function main() {
  const agilityWeapons = await ethers.getContractAt("AgilityWeapons", agilityWeaponsAddy);
  const agilityGears = await ethers.getContractAt("AgilityGears", agilityGearsAddy);

  // AGILITY WEAPONS
  await agilityWeapons.createWeapon(ethers.parseEther("750"), ethers.parseEther("10"), 7, 5, "Wingblade of Volaris", 0, wS, 6);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await agilityWeapons.addSupply(0, 10);

  await agilityWeapons.createWeapon(ethers.parseEther("1500"), ethers.parseEther("14"), 11, 7, "Velocis Fang", 0, wS, 12);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await agilityWeapons.addSupply(1, 10);

  // AGILITY GEARS
  await agilityGears.createGear(ethers.parseEther("750"), ethers.parseEther("10"), 9, 5, "Aegis Volaris", 0, wS, 6);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await agilityGears.addSupply(0, 10);

  await agilityGears.createGear(ethers.parseEther("1500"), ethers.parseEther("14"), 13, 7, "Aegis Celeritas", 0, wS, 12);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await agilityGears.addSupply(1, 10);

  // Modify
  // await agilityWeapons.modifyWeapon(0, ethers.parseEther("10"), ethers.parseEther("0.08"), 7, 1, "Primus Spatha", 0, wS, 6);
  // await agilityWeapons.modifyWeapon(1, ethers.parseEther("12"), ethers.parseEther("0.1"), 11, 1, "Primus Spatha 2", 0, wS, 12);

  // await agilityGears.modifyGear(0, ethers.parseEther("10"), ethers.parseEther("0.08"), 9, 1, "Aegis Honorum", 0, wS, 6);
  // await agilityGears.modifyGear(1, ethers.parseEther("12"), ethers.parseEther("0.1"), 13, 1, "Aegis Honorum 2", 0, wS, 12);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});