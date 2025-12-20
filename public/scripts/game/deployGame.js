// We require the Hardhat Runtime Environment explicitly here. This is optional
// but useful for running the script in a standalone fashion through `node <script>`.
//
// You can also run a script with `npx hardhat run <script>`. If you do that, Hardhat
// will compile your contracts, add the Hardhat Runtime Environment's members to the
// global scope, and execute the script.
const { ethers } = require("hardhat");

const managerAddy = "";
const tokenAddy = "";

const owner = "";
const front = "";
const scriptAddy = "";

const nullAddress = "0x0000000000000000000000000000000000000000";

async function main() {
  const token = await ethers.getContractAt("Rome", tokenAddy);

  // Game Manager
  const GameManager = await ethers.getContractFactory("GameManager");
  const gameManager = await GameManager.deploy(owner);

  await gameManager.waitForDeployment();
  const gameManagerAddy = await gameManager.getAddress();

  console.log("Game Manager deployed to:", gameManagerAddy);

  // Randomizer
  const Randomizer = await ethers.getContractFactory("Randomizer");
  const randomizer = await Randomizer.deploy();

  await randomizer.waitForDeployment();
  const randomizerAddy = await randomizer.getAddress();

  console.log("Randomizer deployed to:", randomizerAddy);

  // Warrior
  const Warrior = await ethers.getContractFactory("Warrior");
  const warrior = await Warrior.deploy(managerAddy, gameManagerAddy);

  await warrior.waitForDeployment();
  const warriorAddy = await warrior.getAddress();

  console.log("Warrior deployed to:", warriorAddy);

  // Arena
  const Arena = await ethers.getContractFactory("Arena");
  const arena = await Arena.deploy(managerAddy, gameManagerAddy);

  await arena.waitForDeployment();
  const arenaAddy = await arena.getAddress();

  console.log("Arena deployed to:", arenaAddy);

  // Common weapons
  const CommonWeapons = await ethers.getContractFactory("CommonWeapons");
  const commonWeapons = await CommonWeapons.deploy(managerAddy, gameManagerAddy);

  await commonWeapons.waitForDeployment();
  const commonWeaponsAddy = await commonWeapons.getAddress();

  console.log("Common weapons deployed to:", commonWeaponsAddy);

  // Common gears
  const CommonGears = await ethers.getContractFactory("CommonGears");
  const commonGears = await CommonGears.deploy(managerAddy, gameManagerAddy);

  await commonGears.waitForDeployment();
  const commonGearsAddy = await commonGears.getAddress();

  console.log("Common gears deployed to:", commonGearsAddy);

  // Arena Weapons
  const ArenaWeapons = await ethers.getContractFactory("ArenaWeapons");
  const arenaWeapons = await ArenaWeapons.deploy(managerAddy, gameManagerAddy);

  await arenaWeapons.waitForDeployment();
  const arenaWeaponsAddy = await arenaWeapons.getAddress();

  console.log("Arena weapons deployed to:", arenaWeaponsAddy);

  // Arena Leaderboard
  const ArenaLeaderboard = await ethers.getContractFactory("ArenaLeaderboard");
  const arenaLeaderboard = await ArenaLeaderboard.deploy(managerAddy, gameManagerAddy);

  await arenaLeaderboard.waitForDeployment();
  const arenaLeaderboardAddy = await arenaLeaderboard.getAddress();

  console.log("Arena leaderboard deployed to:", arenaLeaderboardAddy);

  // Sestertius
  const Sestertius = await ethers.getContractFactory("Sestertius");
  const sestertius = await Sestertius.deploy(managerAddy, gameManagerAddy);

  await sestertius.waitForDeployment();
  const sestertiusAddy = await sestertius.getAddress();

  console.log("Sestertius deployed to:", sestertiusAddy);

  // Baths
  const Baths = await ethers.getContractFactory("PublicBath");
  const baths = await Baths.deploy(gameManagerAddy);

  await baths.waitForDeployment();
  const bathsAddy = await baths.getAddress();

  console.log("Baths deployed to:", bathsAddy);

  // Daily quests
  const DailyQuest = await ethers.getContractFactory("DailyQuest");
  const dailyQuest = await DailyQuest.deploy(gameManagerAddy);

  await dailyQuest.waitForDeployment();
  const dailyQuestAddy = await dailyQuest.getAddress();

  console.log("Daily quests deployed to:", dailyQuestAddy);

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  // Manager setters
  await gameManager.setContract("Randomizer", randomizerAddy);
  await gameManager.setContract("Warrior", warriorAddy);
  await gameManager.setContract("Arena", arenaAddy);
  await gameManager.setContract("ArenaWeapons", arenaWeaponsAddy);

  console.log("Waiting for 10s...");
  await new Promise((resolve) => setTimeout(resolve, 10000));

  await gameManager.setContract("ArenaLeaderboard", arenaLeaderboardAddy);
  await gameManager.setContract("Sestertius", sestertiusAddy);
  await gameManager.setContract("DailyQuest", dailyQuestAddy);
  console.log("Game contracts ready");

  // Granting roles
  await gameManager.grantRoleByNameBatch("SES_DISTRIBUTOR", [arenaAddy, dailyQuestAddy, arenaLeaderboardAddy]);
  console.log("Sestertius distributors granted");
  await gameManager.grantRoleByNameBatch("SES_TRADER", [arenaAddy, bathsAddy, nullAddress]);
  console.log("Sestertius traders granted");
  await gameManager.grantRoleByNameBatch("ARENA", [arenaAddy]);
  console.log("Arena granted");
  await gameManager.grantRoleByNameBatch("HEALER", [bathsAddy]);
  console.log("Baths granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await gameManager.grantRoleByNameBatch("XP_DISTRIBUTOR", [arenaAddy, dailyQuestAddy, arenaLeaderboardAddy]);
  console.log("XP distributors granted");
  await gameManager.grantRoleByNameBatch("WARRIOR_TRADER", [arenaAddy, bathsAddy]);
  console.log("Warrior traders granted");
  await gameManager.grantRoleByNameBatch("WEAPON", [commonWeaponsAddy, arenaWeaponsAddy]);
  console.log("Weapons granted");
  await gameManager.grantRoleByNameBatch("GEAR", [commonGearsAddy]);
  console.log("Gears granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  // Update everywhere
  await warrior.update();
  await arena.update();
  await arenaWeapons.update();
  await arenaLeaderboard.update();

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await commonWeapons.update();
  await commonGears.update();
  await sestertius.update();

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  await baths.update();
  await dailyQuest.update();
  console.log("Contracts updated");

  // Exclude arena from fee

  await token.excludeFromFee([arenaAddy]);
  console.log("Arena excluded from fee");

  // Grant game admin role to front
  await gameManager.grantRoleByName("GAME_ADMIN", front);
  console.log("Game admin granted");
  await gameManager.grantRoleByName("GAME_ADMIN", scriptAddy);
  console.log("Game admin granted");

  console.log("Waiting for 5s...");
  await new Promise((resolve) => setTimeout(resolve, 5000));

  // Create quests
  await dailyQuest.createQuest("Daily game", "Play a game today", 1, 10, ethers.parseEther("20"));
  await dailyQuest.createQuest("Daily kills", "Kill 2 warriors today", 2, 20, ethers.parseEther("30"));
  await dailyQuest.createQuest("Daily damages", "Deal 100 damages today", 20, 30, ethers.parseEther("30"));
  console.log("Daily quest created");

  // // Verifications
  // console.log("Waiting for 30s before verification...");
  // await new Promise((resolve) => setTimeout(resolve, 30000));

  // try {
  //   await hre.run("verify:verify", {
  //     address: warriorAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: arenaAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: arenaWeaponsAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: arenaLeaderboardAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: commonWeaponsAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: commonGearsAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: sestertiusAddy,
  //     constructorArguments: [managerAddy, gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: bathsAddy,
  //     constructorArguments: [gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }

  // try {
  //   await hre.run("verify:verify", {
  //     address: dailyQuestAddy,
  //     constructorArguments: [gameManagerAddy],
  //     force: true,
  //   });
  //   console.log("Contract verified on Etherscan");
  // } catch (error) {
  //   console.error("Failed to verify contract:", error);
  // }
}

// We recommend this pattern to be able to use async/await everywhere
// and properly handle errors.
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
