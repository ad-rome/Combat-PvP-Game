const { ethers } = require("hardhat");

const LPCreatorAddy = "";
const tokenAddy = "";
const amount = ethers.parseEther("125");

async function main() {
  const lpCreator = await ethers.getContractAt("LPCreator", LPCreatorAddy);
  const token = await ethers.getContractAt("Token", tokenAddy);

  // await lpCreator.addSRewards({value: ethers.parseEther("900")});
  // console.log("Rewards sent");

  // await token.approve(LPCreatorAddy, amount);
  // console.log("Token approved");

  // console.log("Waiting for 10s...");
  // await new Promise((resolve) => setTimeout(resolve, 10000));

  // await lpCreator.addTokenRewards(amount);
  // console.log("Token rewards sent");

  await lpCreator.withdrawS(ethers.parseEther("56.636095855690972089"));
  console.log("Tokens withdrawn");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
