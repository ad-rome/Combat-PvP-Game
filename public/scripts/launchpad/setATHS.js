const { ethers } = require("hardhat");

const launchpadAddy = "";
const ATHSAddy = "";

const amountToDistribute = ethers.parseEther("5000");

async function main() {
  const launchpad = await ethers.getContractAt("Launchpad", launchpadAddy);
  const ATHS = await ethers.getContractAt("Athens", ATHSAddy);

  await launchpad.setATHS(ATHSAddy);
  console.log("ATHS set");

  await ATHS.transfer(launchpadAddy, amountToDistribute);
  console.log("Transfered to launchpad");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
