const { ethers } = require("hardhat");

const warriorAddy = "";

async function main() {
  const warrior = await ethers.getContractAt("Warrior", warriorAddy);

  await warrior.setBaseURI("");
  console.log("Base URI set");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
