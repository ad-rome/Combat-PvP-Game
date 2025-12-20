const { ethers } = require("hardhat");

const arenaAddy = "";

async function main() {
  const arena = await ethers.getContractAt("Arena", arenaAddy);

  // await arena.setRegistrationDuration(3600);
  // console.log("Registration duration set");

  // await arena.setRoundDuration(180);
  // console.log("Round duration set");

  // await arena.setMinWarriors(3);
  // console.log("Min warriors set");

  // await arena.setGameStopsAt(2);
  // console.log("Game stops at set");

  // await arena.openRegistrations();
  // console.log("Registrations opened");

  // await arena.endGame();
  // console.log("Game ended");

  // await arena.stopGame();
  // console.log("Game stopped");

  // await arena.setRegistrationPrice(ethers.parseEther("3"));
  // console.log("Registration price set");

  // await arena.setSestertiusPizePool(ethers.parseEther("100"));
  // console.log("Sestertius pize pool set");

  await arena.setXpDamagesRatio(30);
  console.log("Xp damages ratio set");

  await arena.setXpRegistration(25);
  console.log("Xp bonus set");

  // await arena.setFeeToTreasury(0);
  // console.log("Fee to treasury set");

  // await arena.setBaseRegistrationPrices(ethers.parseEther("0.5"));
  // console.log("Base registration prices set");

  // await arena.setLvlMultiplier(10);
  // console.log("Lvl multiplier set");

  // await arena.withdrawERC20("", ethers.parseEther("6.74"));
  // console.log("Tokens withdrawn");

  // await arena.setBaseRegistrationPrices(0);
  // console.log("Base registration prices set");

  // await arena.setAdditionalBots(1);
  // console.log("Additional bots set");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
