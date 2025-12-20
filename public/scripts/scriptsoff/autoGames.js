const { ethers } = require("ethers");
const WebSocket = require("ws");
const TelegramBot = require("node-telegram-bot-api");

const ABI = [
  "function openRegistrations() external",
  "function endGame() external",
  "function gameId() view returns (uint256)",
  "function games(uint256) view returns (uint256, uint256, uint256, uint256, uint256, uint256)",
  "event RegistrationOpened(uint256 gameId, uint256 firstRoundStartTime)",
  "event GameEnded(uint256 gameId, uint256 totalWarriorsLeft, uint256[] winners, uint256 timestamp)",
];

const CONTRACT_ADDRESS = "";
const PK = "";
const BOT_TOKEN = "";
const CHAT_ID = "";

if (!PK) {
  console.error("PK environment variable is missing.");
  process.exit(1);
}
if (!CONTRACT_ADDRESS) {
  console.warn("CONTRACT_ADDRESS is not set in the script.");
}
if (!BOT_TOKEN) {
  console.warn(
    "TELEGRAM_BOT_TOKEN environment variable is missing. Notifications disabled."
  );
}
if (!CHAT_ID) {
  console.warn(
    "TELEGRAM_CHAT_ID environment variable is missing. Notifications disabled."
  );
}

const provider = new ethers.JsonRpcProvider(`https://sonic-rpc.publicnode.com`);

const wallet = new ethers.Wallet(PK, provider);
const walletSigner = wallet.connect(provider);

const contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, walletSigner);

const WSS_URL = "wss://sonic-rpc.publicnode.com";
function createWebSocket() {
  const ws = new WebSocket(WSS_URL);
  ws.on("open", () => console.log("WS connection opened"));
  ws.on("close", () => console.warn("WS closed — ethers will reconnect"));
  ws.on("error", (err) => console.error("WS error:", err.message));
  // Add ping mechanism to keep connection alive
  const interval = setInterval(() => {
    if (ws.readyState === WebSocket.OPEN) {
      // console.log("Sending WebSocket ping");
      ws.ping();
    } else {
      // console.log("WebSocket not open, clearing ping interval.");
      clearInterval(interval);
    }
  }, 30000); // Send ping every 30 seconds

  ws.on("close", () => {
    // console.log("WebSocket closed, clearing ping interval.");
    clearInterval(interval); // Clear interval on close as well
  });
  ws.on("error", () => {
    // console.log("WebSocket error, clearing ping interval.");
    clearInterval(interval); // Also clear on error
  });

  return ws;
}
const providerWSS = new ethers.WebSocketProvider(createWebSocket);
const contractWSS = new ethers.Contract(CONTRACT_ADDRESS, ABI, providerWSS);

let bot;
if (BOT_TOKEN) {
  bot = new TelegramBot(BOT_TOKEN);
  console.log("Telegram Bot initialized.");
}

async function sendTelegramNotification(message) {
  if (!bot || !CHAT_ID) {
    console.warn(
      "Telegram Bot not ready or CHAT_ID missing. Skipping notification."
    );
    return;
  }
  try {
    await bot.sendMessage(CHAT_ID, message, { parse_mode: "Markdown" });
    console.log("Telegram notification sent successfully.");
  } catch (error) {
    console.error("Error sending Telegram notification:", error.message);
  }
}

const RETRY_DELAY_MS = 5000;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function isGameOpen() {
  const id = await contract.gameId();
  const game = await contract.games(id);
  console.log(`Game ${id.toString()}, status field = ${game[2].toString()}`);
  return { id, opened: game[2] != 0 };
}

async function openIfNeeded() {
  while (true) {
    try {
      const tx = await contract.openRegistrations();
      console.log(`Sent openRegistrations() (hash: ${tx.hash})`);
      const receipt = await tx.wait();
      console.log(
        `Mined in block ${receipt.blockNumber}, status ${receipt.status}`
      );
      const id = await contract.gameId();
      const g2 = await contract.games(id);
      const ts = Number(g2[2]) * 1000;
      const date = new Date(ts);
      const datePart = date.toLocaleDateString("en-US", {
        weekday: "long",
        month: "long",
        day: "numeric",
        timeZone: "UTC",
      });
      const timePart = date.toLocaleTimeString("en-US", {
        hour: "numeric",
        minute: "2-digit",
        hour12: true,
        timeZone: 'UTC',
      });

      console.log(`${datePart} at ${timePart}`);
      if (g2[2] == 0) throw new Error("Not opened yet");
      console.log(
        `Registrations opened until ${datePart} at ${timePart} UTC for game #${id.toString()}`
      );
      await sendTelegramNotification(
        `*Registrations OPENED* until *${datePart} at ${timePart} UTC* for Game #${id.toString()}!\n` +
          `👉 https://app.romefi.com/?comp=arena`
      );
      return;
    } catch (err) {
      console.error("openIfNeeded retry:", err.message);
      await sleep(RETRY_DELAY_MS);
    }
  }
}

async function init() {
  const { id, opened } = await isGameOpen();
  if (!opened) {
    console.log("⏯ No active game, opening now…");
    await openIfNeeded(id);
  }

  providerWSS.on("block", () => {});

  console.log("Listening for GameEnded…");
  contractWSS.on("GameEnded", async (gameId) => {
    console.log(`GameEnded #${gameId.toString()} detected`);

    console.log("Waiting for 10 minutes...");
    await new Promise((resolve) => setTimeout(resolve, 10 * 60 * 1000));

    await openIfNeeded();
  });
}

init().catch((err) => {
  console.error("Fatal init error:", err);
  process.exit(1);
});
