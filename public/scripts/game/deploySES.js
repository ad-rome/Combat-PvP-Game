// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const gameManagerAddy = "";

const warriorAddy = "";
const arenaAddy = "";
const arenaWeaponsAddy = "";
const arenaLeaderboardAddy = "";
const commonWeaponsAddy = "";
const commonGearsAddy = "";
const bathsAddy = "";
const dailyQuestAddy = "";

async function main() {
//   const gameManager = await ethers.getContractAt(
//     "GameManager",
//     gameManagerAddy
//   );
  const warrior = await ethers.getContractAt("Warrior", warriorAddy);
  const arena = await ethers.getContractAt("Arena", arenaAddy);
//   const arenaWeapons = await ethers.getContractAt(
//     "ArenaWeapons",
//     arenaWeaponsAddy
//   );
//   const arenaLeaderboard = await ethers.getContractAt(
//     "ArenaLeaderboard",
//     arenaLeaderboardAddy
//   );
//   const commonWeapons = await ethers.getContractAt(
//     "CommonWeapons",
//     commonWeaponsAddy
//   );
//   const commonGears = await ethers.getContractAt(
//     "CommonGears",
//     commonGearsAddy
//   );
//   const baths = await ethers.getContractAt("PublicBath", bathsAddy);
//   const dailyQuest = await ethers.getContractAt("DailyQuest", dailyQuestAddy);

//   // Sestertius
//   const Sestertius = await ethers.getContractFactory("Sestertius");
//   const sestertius = await Sestertius.deploy(managerAddy, gameManagerAddy);

//   await sestertius.waitForDeployment();
//   const sestertiusAddy = await sestertius.getAddress();

//   console.log("Sestertius deployed to:", sestertiusAddy);

//   console.log("Waiting for 10s...");
//   await new Promise((resolve) => setTimeout(resolve, 10000));

//   // Manager setters
//   await gameManager.setContract("Sestertius", sestertiusAddy);
//   console.log("Game contracts ready");

  // Update everywhere
  await warrior.update();
  await arena.update();
//   await arenaWeapons.update();
//   await arenaLeaderboard.update();

//   console.log("Waiting for 5s...");
//   await new Promise((resolve) => setTimeout(resolve, 5000));

//   await commonWeapons.update();
//   await commonGears.update();
//   await sestertius.update();

//   console.log("Waiting for 5s...");
//   await new Promise((resolve) => setTimeout(resolve, 5000));

//   await baths.update();
//   await dailyQuest.update();
//   console.log("Contracts updated");
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
