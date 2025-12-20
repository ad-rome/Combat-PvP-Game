const { ethers } = require("hardhat");

const launchpadAddy = "";

async function main() {
  const launchpad = await ethers.getContractAt("Launchpad", launchpadAddy);

  await launchpad.setIsStarted(false);
  console.log("Launchpad started");

  await launchpad.setIsCommitOpen(false);
  console.log("Launchpad commit open");

  await launchpad.openClaim();
  console.log("Claim opened");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
