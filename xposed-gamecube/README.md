# Vivo T3 Ultra GameCube Unlocker (Vector / LSPosed)

Xposed/Vector module targeting `com.vivo.gamecube` on Vivo T3 Ultra (`PD2362F_EX`, Android 16). All hooks run strictly in-memory without modifying `GameCube.apk`.

## Unlocked Features
- **Control Adjustment & Super Gyroscope (`SuperGyroHook.java`)**
- **Touch Sampling Rate & Super Touch (`TouchRateHook.java`)**
- **All 14 Voice Changer Modes (`VoiceChangerHook.java`)**
- **Monster / Monster+ Mode & Custom Game Sound Effects (`ExperimentalHook.java`)**

## Build
```sh
bash build.sh
```
Output: `dist/t3-ultra-gamecube-unlocker.apk`

## Install & Activate
1. Install `dist/t3-ultra-gamecube-unlocker.apk`.
2. Open **Vector Manager** (or LSPosed) → **Modules** → enable **Vivo GameCube Hook** and ensure **Ultra Game Mode (`com.vivo.gamecube`)** is checked in scope.
3. Force-stop `com.vivo.gamecube` (`su -c "am force-stop com.vivo.gamecube"`).
4. Launch **BGMI** and open the Ultra Game Mode side panel.
