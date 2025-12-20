const { ethers } = require("hardhat");

const warriorAddy = "";

async function main() {
  const warrior = await ethers.getContractAt("Warrior", warriorAddy);

  // await warrior.setFreeze(false);
  // console.log("Frozen");

  await warrior.setHealFactor(30);
  console.log("Heal factor set");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
