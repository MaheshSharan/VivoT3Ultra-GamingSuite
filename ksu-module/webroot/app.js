import { runRootCommand } from "./bridge.js";

const MOD_DIR = "/data/adb/modules/t3_ultra_gaming_suite";
const badge = document.getElementById("status-badge");
const badgeText = document.getElementById("badge-text");
const perfVal = document.getElementById("perf-val");
const thermalVal = document.getElementById("thermal-val");
const logPanel = document.getElementById("log-panel");
const logStream = document.getElementById("log-stream");
const buttons = [
  ["btn-all", "all", "Apply Full Suite"],
  ["btn-perf", "perf", "Performance Only"],
  ["btn-thermal", "thermal", "Thermal & Touch Only"],
  ["btn-reset", "reset", "Reset All to Stock"],
];

function setBusy(busy) {
  buttons.forEach(([id]) => {
    document.getElementById(id).disabled = busy;
  });
}

async function refreshStatus() {
  try {
    const out = await runRootCommand(`sh ${MOD_DIR}/action.sh status`);
    const pOn = out.includes("PERF_STATE=1");
    const tOn = out.includes("THERMAL_STATE=1");
    perfVal.textContent = pOn ? "ACTIVE" : "STOCK";
    thermalVal.textContent = tOn ? "ACTIVE" : "STOCK";
    if (pOn && tOn) {
      badge.className = "badge active";
      badgeText.textContent = "Full Active";
    } else if (pOn || tOn) {
      badge.className = "badge active";
      badgeText.textContent = "Partial";
    } else {
      badge.className = "badge";
      badgeText.textContent = "Stock";
    }
    logPanel.classList.remove("hidden");
    logStream.textContent = out.trim();
  } catch (e) {
    badgeText.textContent = "Ready";
  }
}

buttons.forEach(([id, cmd]) => {
  document.getElementById(id).addEventListener("click", async () => {
    setBusy(true);
    try {
      const out = await runRootCommand(`sh ${MOD_DIR}/action.sh ${cmd}`);
      logPanel.classList.remove("hidden");
      logStream.textContent = out.trim();
      await refreshStatus();
    } catch (e) {
      logPanel.classList.remove("hidden");
      logStream.textContent = e.message;
    } finally {
      setBusy(false);
    }
  });
});

refreshStatus();
