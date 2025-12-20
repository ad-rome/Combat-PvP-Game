const { ethers } = require("hardhat");

const tokenAddy = "";
const stakingAddy = "";
const lpAddy = "";

const amountForStaking = ethers.parseEther("15120");

const tokenShare = 30;
const lpShare = 70;

async function main() {
  const token = await ethers.getContractAt("Token", tokenAddy);
  const staking = await ethers.getContractAt("StakingV2", stakingAddy);

  // await token.transfer(stakingAddy, amountForStaking);
  // console.log("Transfered to staking");

  // await staking.createPool(tokenAddy, tokenShare, false);
  // console.log("Token pool created");

  // await staking.createPool(lpAddy, lpShare, true);
  // console.log("LP pool created");

  // await staking.start();
  // console.log("Staking started");

  // await staking.modifyPool(2, lpAddy, lpShare, true, true);
  // console.log("LP pool modified");

  // const res = await staking.userDeposits("0xb2e13b37c5227acd82d02c4cc76d86b85bddad49", 1);
  // console.log(res);

  // await staking.withdrawERC20(lpAddy, ethers.parseEther("733.8714941"));
  // console.log("Token withdrawn");

  // const res3 = await staking.getPendingRewardsForUserForPool(1, "0x634Cf7b4F9294B4f663dDDa5D0B1F1FDc580011E");
  // console.log(res3);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
