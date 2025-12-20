const { ethers } = require("hardhat");

const poolAddy = "";
const tokenAddy = "";
const amount = ethers.parseEther("125");

async function main() {
  const pool = await ethers.getContractAt("Pools", poolAddy);
  const token = await ethers.getContractAt("Token", tokenAddy);

  // await pool.addSRewards({value: ethers.parseEther("600")});
  // console.log("Rewards sent");

  // await token.approve(poolAddy, amount);
  // console.log("Token approved");

  // console.log("Waiting for 10s...");
  // await new Promise((resolve) => setTimeout(resolve, 10000));

  // await pool.addTokenRewards(amount);
  // console.log("Token rewards sent");

  await pool.withdrawETH(ethers.parseEther("931.203319581493079651"));
  console.log("Tokens withdrawn");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
