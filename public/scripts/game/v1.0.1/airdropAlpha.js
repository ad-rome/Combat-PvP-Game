const { ethers } = require("hardhat");

const alphaWeaponsAddy = "";
const alphaGearsAddy = "";

const recipients = [];

async function main() {
  const alphaWeapons = await ethers.getContractAt(
    "AlphaWeapons",
    alphaWeaponsAddy
  );
  const alphaGears = await ethers.getContractAt("AlphaGears", alphaGearsAddy);

  // ALPHA WEAPONS
  await alphaWeapons.airdropWeapon(0, recipients);
  console.log("Weapon airdropped");

  // ALPHA GEARS
  await alphaGears.airdropGear(0, recipients);
  console.log("Gear airdropped");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
