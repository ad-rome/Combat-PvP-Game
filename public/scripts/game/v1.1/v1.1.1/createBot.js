const { ethers } = require("hardhat");

const botAddy = "";
const commonWeaponsAddy = "";
const commonGearsAddy = "";

async function main() {
  const bot = await ethers.getContractAt("BotTemplate", botAddy);

  await bot.createTemplate("Centurio Decimus", 2, 110, 8, 8, 18, commonWeaponsAddy, 0, commonGearsAddy, 0);
  console.log("Bot created");

  await bot.createTemplate("Centurio Maximus", 3, 110, 10, 10, 20, commonWeaponsAddy, 1, commonGearsAddy, 1);
  console.log("Bot created");

  await bot.createTemplate("Centurio Spurius", 2, 100, 6, 6, 24, commonWeaponsAddy, 1, commonGearsAddy, 1);
  console.log("Bot created");

  await bot.createTemplate("Centurio Quintus", 2, 100, 14, 14, 16, commonWeaponsAddy, 1, commonGearsAddy, 1);
  console.log("Bot created");

  await bot.createTemplate("Centurio Titus", 4, 120, 10, 10, 26, commonWeaponsAddy, 2, commonGearsAddy, 2);
  console.log("Bot created");

  await bot.modifyTemplateStats(0, 110, 8, 18, 8);
  console.log("Bot modified");

  await bot.modifyTemplateStats(1, 110, 10, 20, 10);
  console.log("Bot modified");

  await bot.modifyTemplateStats(2, 100, 6, 24, 6);
  console.log("Bot modified");

  await bot.modifyTemplateStats(3, 100, 14, 16, 14);
  console.log("Bot modified");

  await bot.modifyTemplateStats(4, 120, 10, 26, 10);
  console.log("Bot modified");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});