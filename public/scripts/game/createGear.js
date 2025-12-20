const { ethers } = require("hardhat");

const gearsAddy = "";

async function main() {
  const gears = await ethers.getContractAt("CommonGears", gearsAddy);

  await gears.createGear(ethers.parseEther("350"), ethers.parseEther("6"), 2, 2, "Splintered Shield", 0);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gears.addSupply(0, 30);

  await gears.createGear(ethers.parseEther("1400"), ethers.parseEther("9"), 4, 4, "Pit Guard", 0);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gears.addSupply(1, 20);

  await gears.createGear(ethers.parseEther("3500"), ethers.parseEther("12"), 6, 6, "Steel Barrier", 0);
  console.log("Gear created");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gears.addSupply(2, 15);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});