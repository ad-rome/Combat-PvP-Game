const { ethers } = require("hardhat");

const predictionAddy = "";
const pointsAccumulatorAddy = "";
const sesAddy = "";

async function main() {
  const prediction = await ethers.getContractAt("Prediction", predictionAddy);
  const pointsAccumulator = await ethers.getContractAt("PointsAccumulator", pointsAccumulatorAddy);

  // await prediction.update();
  // console.log("Prediction updated");

  // await prediction.startRounds();
  // console.log("Prediction started");

  //   await prediction.setRoundDuration(180);
  //   console.log("Round duration set");

    // await prediction.setVotingDuration(2400);
    // console.log("Voting duration set");

  // await prediction.setPointPerRound(300);
  // console.log("Point per round set");

  // const res = await prediction.getPendingRewards("");
  // console.log(res);

  // await prediction.setIsOpen(false);
  // console.log("Prediction closed");

//   await pointsAccumulator.setCanManage(sesAddy, true);
// console.log("SES can manage points");

await prediction.withdrawS(ethers.parseEther("339.659254498875790072"));
console.log("S withdrawn");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
