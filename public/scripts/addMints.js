const { ethers } = require("hardhat");

const burnAddy = "";
const amount = ethers.parseEther("19000");
const ratio = "100";
const price = ethers.parseEther("0.00001");

async function main() {

    const burn = await ethers.getContractAt("bToken", burnAddy);

    await burn.setMintRatio(ratio);
    console.log("Ratio set");

    await burn.setMintPrice(price);
    console.log("Price set");

    // await burn.addAvailableMints(amount);
    // console.log("Mints added");

    // await burn.setWhitelist("0x04d207403460bD6EB842fdad28091fD294061a7F", true);
    // console.log("Free transfers set");

    // await burn.transfer("0xE21225c5B2218E7F282b99c88B26C69a21B6f833", ethers.parseEther("1"));
    // console.log("Transfered to front");

    // const res = await burn.getUnlockedForUser("0xEDeEd75328937a17749C1a59772E2EC79eB51314");
    // console.log(res);

    // const res2 = await burn.userMintInfos("0xd7F4711bAFB2E2b0D42DCbcFF195F0E79dd272e5");
    // console.log(res2);

    // await burn.setVestingDuration(60);
    // console.log("Vesting duration set");

    // const res = await burn.getUnlockedForUser("0xD957dB2CcA68DB9763859DE35CD352E919bc5B88");
    // console.log(res);

    // const res2 = await burn.userMintInfos("0xD957dB2CcA68DB9763859DE35CD352E919bc5B88");
    // console.log(res2);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });