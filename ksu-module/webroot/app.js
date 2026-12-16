import { runRootCommand } from "./bridge.js";

const MOD_DIR = "/data/adb/modules/t3_ultra_gaming_suite";

const els = {
  badge: document.getElementById("status-badge"),
  badgeText: document.getElementById("badge-text"),
  perfVal: document.getElementById("perf-val"),
  thermalVal: document.getElementById("thermal-val"),
  hwVal: document.getElementById("hw-val"),
  sysVal: document.getElementById("sys-val"),
  logPanel: document.getElementById("log-panel"),
  logStream: document.getElementById("log-stream"),
};

const actions = [
  { id: "btn-all", cmd: "all", label: "Apply Full Suite" },
  { id: "btn-perf", cmd: "perf", label: "Performance Only" },
  { id: "btn-thermal", cmd: "thermal", label: "Thermal & Touch Only" },
  { id: "btn-reset", cmd: "reset", label: "Reset All to Stock" },
];

const state = {
  busyCmd: null,
  ready: false,
  perfOn: false,
  thermalOn: false,
  hwText: "--",
  sysText: "--",
  error: null,
  log: "",
};

function parseField(out, key) {
  const line = out.split("\n").find((l) => l.trim().startsWith(key));
  if (!line) return "";
  const idx = line.indexOf(":");
  return idx === -1 ? "" : line.slice(idx + 1).trim();
}

function formatGpuOpp(raw) {
  if (!raw) return "--";
  if (raw.includes("disabled")) return "Auto";
  const m = raw.match(/\b(\d+)\b/);
  return m ? `OPP ${m[1]}` : raw;
}

function formatDram(raw) {
  const hz = Number(raw);
  if (!Number.isFinite(hz) || hz <= 0) return "--";
  return `${(hz / 1e9).toFixed(1)} Gbps`;
}

function renderButton(action) {
  const btn = document.getElementById(action.id);
  const isRunning = state.busyCmd === action.cmd;
  let disabled = Boolean(state.busyCmd) || !state.ready;

  if (!disabled) {
    if (action.cmd === "all") disabled = state.perfOn && state.thermalOn;
    if (action.cmd === "perf") disabled = state.perfOn;
    if (action.cmd === "thermal") disabled = state.thermalOn;
    if (action.cmd === "reset") disabled = !state.perfOn && !state.thermalOn;
  }

  btn.disabled = disabled;
  btn.setAttribute("aria-busy", String(isRunning));
  btn.replaceChildren();

  if (isRunning) {
    const spinner = document.createElement("span");
    spinner.className = "spinner";
    spinner.setAttribute("aria-hidden", "true");
    btn.appendChild(spinner);
  }

  const label = document.createElement("span");
  label.className = "btn-label";
  label.textContent = isRunning ? `${action.label}...` : action.label;
  btn.appendChild(label);
}

function render() {
  els.perfVal.textContent = state.ready ? (state.perfOn ? "ACTIVE" : "STOCK") : "--";
  els.perfVal.classList.toggle("on", state.ready && state.perfOn);

  els.thermalVal.textContent = state.ready ? (state.thermalOn ? "ACTIVE" : "STOCK") : "--";
  els.thermalVal.classList.toggle("on", state.ready && state.thermalOn);

  els.hwVal.textContent = state.hwText;
  els.sysVal.textContent = state.sysText;

  if (state.error) {
    els.badge.className = "badge error";
    els.badgeText.textContent = "Unavailable";
  } else if (!state.ready) {
    els.badge.className = "badge";
    els.badgeText.textContent = "Checking";
  } else if (state.perfOn && state.thermalOn) {
    els.badge.className = "badge active";
    els.badgeText.textContent = "Full Active";
  } else if (state.perfOn) {
    els.badge.className = "badge partial";
    els.badgeText.textContent = "Perf Active";
  } else if (state.thermalOn) {
    els.badge.className = "badge partial";
    els.badgeText.textContent = "Thermal Active";
  } else {
    els.badge.className = "badge";
    els.badgeText.textContent = "Stock";
  }

  actions.forEach(renderButton);

  if (state.log) {
    els.logPanel.classList.remove("hidden");
    els.logStream.textContent = state.log;
  } else {
    els.logPanel.classList.add("hidden");
  }
}

async function refreshStatus(keepLog = false) {
  try {
    const out = await runRootCommand(`sh ${MOD_DIR}/action.sh status`);
    const gpu = formatGpuOpp(parseField(out, "GPU OPP"));
    const dram = formatDram(parseField(out, "DRAM min_freq"));
    const idleGov = parseField(out, "cpuidle gov") || "--";
    const dispIdle = parseField(out, "Display Idle");

    state.ready = true;
    state.error = null;
    state.perfOn = out.includes("PERF_STATE=1");
    state.thermalOn = out.includes("THERMAL_STATE=1");
    state.hwText = `${gpu} • ${dram}`;
    state.sysText = `${idleGov} • ${dispIdle ? `${dispIdle} ms` : "--"}`;
    if (!keepLog) state.log = out.trim();
  } catch (e) {
    state.ready = false;
    state.error = e.message;
    state.hwText = "--";
    state.sysText = "--";
    state.log = e.message;
  }
  render();
}

actions.forEach(({ id, cmd }) => {
  document.getElementById(id).addEventListener("click", async () => {
    if (state.busyCmd) return;
    state.busyCmd = cmd;
    render();
    try {
      const out = await runRootCommand(`sh ${MOD_DIR}/action.sh ${cmd}`);
      state.log = out.trim();
      await refreshStatus(true);
    } catch (e) {
      state.log = e.message;
      await refreshStatus(true);
    } finally {
      state.busyCmd = null;
      render();
    }
  });
});

render();
refreshStatus();
