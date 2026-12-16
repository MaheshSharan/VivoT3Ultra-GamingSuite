# VivoT3Ultra-GamingSuite (`PD2362F_EX`)

All-in-one KernelSU and Vector Xposed gaming suite for the Vivo T3 Ultra (PD2362F_EX) that unlocks hidden GameCube side-panel features—Monster/Monster+ Mode, all 13 Voice Changer effects, Super Gyro, Touch Rate, Custom Game Sound Effects, and 120Hz BGMI—without ever touching game files or memory, while pushing system performance beyond stock limits through patched PowerHAL/thermal configs, locked 1.80/2.90/3.00 GHz CPU clusters, GPU OPP 4 (1000 MHz Top / 981 MHz Stack) with all 11/11 shader cores, 6.4 Gbps DRAM, `teo` cpuidle, scheduler/UFS/VM tuning, and dedicated CPU pinning for GPU, Display, and Touch SPI3 IRQs, all with instant one-tap stock reset and clean uninstall support.

> [!IMPORTANT]
> This is an experimental suite created via AI-assisted reverse engineering on my personal PD2362F_EX to locate and patch OEM nerfs; use it strictly at your own risk, as I am not responsible for any hardware, software, or account issues.

## Architecture
- **`core/`** — Single source of truth shared by KernelSU, WebUI, and PC ADB scripts:
  - `core/vendor_configs/` — Patched vendor/PowerHAL/UEPP XMLs
  - `core/scripts/lib.sh` — Shared mount, IRQ, C-state, and sysfs helpers
  - `core/scripts/perf.sh` — PowerHAL (`powercontable`/`powerscntbl`), CPU (`1.80/2.90/3.00 GHz`), GPU OPP 4 (`1000/981 MHz`), `11/11` cores (`dcs_mode=0`, `always_on`), DRAM `6.4 Gbps`, Task Turbo `15`, `cpu7/core_ctl/min_cpus=1`, `teo` C-states, `mq-deadline` (`nr_requests=96`), GPU/Display IRQs off `cpu0`
  - `core/scripts/thermal_touch.sh` — Raised UEPP `Temperature_PD2362F_EX.xml`, GameCube `120 Hz`, Gyro prediction, Display `idletime=1000`, Touch SPI3 IRQ `98` → `cpu2`
- **`ksu-module/`** — Thin KernelSU wrapper (`customize.sh` installs module + bundled APK; `uninstall.sh` reverts everything & uninstalls APK; `webroot/` provides per-profile toggles)
- **`xposed-gamecube/`** — Vector/LSPosed module (`t3-ultra-gamecube-unlocker.apk`) scoped strictly to `com.vivo.gamecube`
- **`scripts/pc/`** — Thin ADB batch wrappers (`apply_suite.bat` / `reset_suite.bat`) executing `core/scripts/`
- **`tools/release.sh`** — One-command builder for APK + unified flashable `.zip`

## Quick Install (Temp Root + KernelSU)
1. *(One-time, for GameCube UI unlocks)* Flash **Zygisk Next** + **Vector** (`-zygisk-release.zip`).
2. Flash **`dist/T3_Ultra_Gaming_Suite.zip`** in KernelSU Manager (automatically installs both the KernelSU module and `t3-ultra-gamecube-unlocker.apk`).
3. Tap **Soft Restart** in KernelSU Manager and enable **Vivo GameCube Hook** in Vector Manager scoped to **Ultra Game Mode (`com.vivo.gamecube`)**.
4. Use KernelSU WebUI (**`< > Open`**) or **Action** to toggle **Full Suite**, **Performance Only**, **Thermal & Touch Only**, or **Reset All to Stock**.
