// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const tokenAddy = "";
const oldLPCreatorAddy = "";

async function main() {
  const token = await ethers.getContractAt("Token", tokenAddy);

  // LP Creator
  const LPCreator = await ethers.getContractFactory("LPCreatorWrapper");
  const lpCreator = await LPCreator.deploy(managerAddy);

  await lpCreator.waitForDeployment();
  const lpCreatorAddy = await lpCreator.getAddress();

  console.log("New LP Creator deployed to:", lpCreatorAddy);

  // // Update everywhere
  await lpCreator.update();
  console.log("Contracts updated");

  await lpCreator.setOldLPCreator(oldLPCreatorAddy);
  console.log("Old LP Creator set");

  // Exclude lpCreator from fee
  await token.excludeFromFee([lpCreatorAddy]);
  console.log("LP Creator excluded from fee");

  const pairAddy = await token.pair();
  console.log("Pair: " + pairAddy);

  await lpCreator.setLPToken(pairAddy);
  console.log("Pair set");
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
