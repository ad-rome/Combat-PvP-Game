const { ethers } = require("hardhat");

const alphaWeaponsAddy = "";
const burnedWeaponsAddy = "";

const alphaGearsAddy = "";
const burnedGearsAddy = "";

const bTokenAddy = "";
const nullAddress = "0x0000000000000000000000000000000000000000";

const treasuryAddy = "";

async function main() {
  const alphaWeapons = await ethers.getContractAt("AlphaWeapons", alphaWeaponsAddy);
  const burnedWeapons = await ethers.getContractAt("BurnedWeapons", burnedWeaponsAddy);
  const alphaGears = await ethers.getContractAt("AlphaGears", alphaGearsAddy);
  const burnedGears = await ethers.getContractAt("BurnedGears", burnedGearsAddy);

  const bToken = await ethers.getContractAt("bToken", bTokenAddy);

  await bToken.setWhitelist(treasuryAddy, true);
  console.log("Whitelisted");

  // BURNED WEAPONS

  await burnedWeapons.createWeapon(ethers.parseEther("400"), ethers.parseEther("5"), 7, 3, "Burned Gladius", 0, bTokenAddy);
  console.log("Weapon created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await burnedWeapons.addSupply(0, 20);

  // BURNED GEARS
  await burnedGears.createGear(ethers.parseEther("400"), ethers.parseEther("5"), 9, 3, "Burned Aegis", 0, bTokenAddy);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await burnedGears.addSupply(0, 20);

  // ALPHA WEAPONS
  await alphaWeapons.createWeapon(0, 0, 10, 5, "Primus Spatha", 0, nullAddress);
  console.log("Weapon created");

  // ALPHA GEARS
  await alphaGears.createGear(0, 0, 13, 5, "Aegis Honorum", 0, nullAddress);
  console.log("Gear created");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});