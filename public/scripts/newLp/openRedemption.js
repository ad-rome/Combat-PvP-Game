const { ethers } = require("hardhat");

const newLpCreatorAddy = "";
const oldLPCreatorAddy = "";

async function main() {
    const lpCreator = await ethers.getContractAt("LPCreatorWrapper", newLpCreatorAddy);
    const oldLPCreator = await ethers.getContractAt("LPCreator", oldLPCreatorAddy);

    // await oldLPCreator.setIsOpen(false);
    // console.log("Old LP Creator closed");

    // await lpCreator.setRedemptionOpen(true);
    // console.log("Redemptions opened");

    const res = await lpCreator.getTotalLpQtyForUser("0x7A9DA931894463D3e5a01B383Bc33F32adAEd4F4");
    console.log(res);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });