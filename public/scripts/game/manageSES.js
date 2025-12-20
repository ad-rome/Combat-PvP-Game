const { ethers } = require("hardhat");

const gameManagerAddy = "";
const warriorAddy = "";
const sestertiusAddy = "";

const arenaAddy = "";

async function main() {
  const gameManager = await ethers.getContractAt("GameManager", gameManagerAddy);
  const warrior = await ethers.getContractAt("Warrior", warriorAddy);
  const sestertius = await ethers.getContractAt("Sestertius", sestertiusAddy);

  await gameManager.grantRoleByNameBatch("SES_TRADER", [arenaAddy]);
  await gameManager.grantRoleByNameBatch("WARRIOR_TRADER", [arenaAddy]);

  await warrior.setFreeTransfers(false);
  console.log("Free transfers set");

  await sestertius.setFreeTransfers(false);
  console.log("Free transfers set");

  // await warrior.setFreeze(false);
  // console.log("Frozen");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});