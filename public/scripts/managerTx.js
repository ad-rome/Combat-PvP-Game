const { ethers } = require("hardhat");

const managerAddy = "";
const wS = "";

async function main() {

    const manager = await ethers.getContractAt("Manager", managerAddy);
    
    await manager.setContract("WS", wS);
    console.log("WS set");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });