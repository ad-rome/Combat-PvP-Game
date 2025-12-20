const { ethers } = require("hardhat");

const newLpCreatorAddy = "";

const burnAddy = "";
const managerAddy = "";

async function main() {
    const lpCreator = await ethers.getContractAt("LPCreatorWrapper", newLpCreatorAddy);
    const burn = await ethers.getContractAt("bToken", burnAddy);
    const manager = await ethers.getContractAt("Manager", managerAddy);

    await manager.setContract("LPCreator", newLpCreatorAddy);
    console.log("Manager ready");

    await burn.update();
    console.log("Contracts updated");

    await lpCreator.setMaxLPLocked(ethers.parseEther("3000"));
    console.log("Max locked set");

    await lpCreator.setIsOpen(true);
    console.log("LP Creator opened");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });