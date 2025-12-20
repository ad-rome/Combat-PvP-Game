const { ethers } = require("hardhat");

const xSHADOWDistributor = "";
const xSHADOWAddy = "";
const amount = ethers.parseEther("6.821");

async function main() {
  const Distributor = await ethers.getContractAt("x33Distributor", xSHADOWDistributor);
  const token = await ethers.getContractAt("Token", xSHADOWAddy);

  await token.approve(xSHADOWDistributor, amount);
  console.log("SHADOW approved");

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  await Distributor.addTokenRewards(amount);
  console.log("SHADOW rewards sent");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});