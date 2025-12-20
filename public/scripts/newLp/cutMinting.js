const { ethers } = require("hardhat");

const burnAddy = "";
const managerAddy = "";

const nullAddress = "0x0000000000000000000000000000000000000000";
const tokenAddy = "";

async function main() {
    const burn = await ethers.getContractAt("bToken", burnAddy);
    const manager = await ethers.getContractAt("Manager", managerAddy);

    await manager.setContract("Token", nullAddress);
    console.log("Manager ready");

    await burn.update();
    console.log("Contracts updated");

    await manager.setContract("Token", tokenAddy);
    console.log("Token set");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });