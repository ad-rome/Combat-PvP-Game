const { ethers } = require("hardhat");

const bathAddy = "";

async function main() {
  const bath = await ethers.getContractAt("PublicBath", bathAddy);

  await bath.setTimeForOneHP(15);
  console.log("Time for one HP set");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
