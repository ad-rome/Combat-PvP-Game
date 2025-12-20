const { ethers } = require("hardhat");

const launchpadAddy = "";

const tokenAddy = "";
const tokenPrice = ethers.parseEther("0.01");
const tokenAvailable = ethers.parseEther("990000");

const OS = "0xb1e25689D55734FD3ffFc939c4C3Eb52DFf8A794";
const OSPrice = ethers.parseEther("0.066");
const OSAvailable = ethers.parseEther("1755000");

const USDC = "0x29219dd400f2Bf60E5a23d13Be72B486D4038894";
const USDCPrice = ethers.parseUnits("0.034", 6);
const USDCAvailable = ethers.parseEther("1755000");

const amountForBurn = ethers.parseEther("250000");
const amountForLP = ethers.parseEther("250000");

async function main() {
  const launchpad = await ethers.getContractAt("Launchpad", launchpadAddy);

  // await launchpad.create(tokenAddy, tokenPrice, tokenAvailable);
  // console.log("Token bond created");

  // await launchpad.create(OS, OSPrice, OSAvailable);
  // console.log("OS bond created");

  // await launchpad.create(USDC, USDCPrice, USDCAvailable);
  // console.log("USDC bond created");

  // await launchpad.setForBurnStakers(amountForBurn);
  // console.log("For burn stakers set");

  // await launchpad.setForLpCreators(amountForLP);
  // console.log("For lp creators set");

  await launchpad.setIsStarted(false);
  console.log("Launchpad started");

  await launchpad.setIsCommitOpen(false);
  console.log("Launchpad commit open");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
