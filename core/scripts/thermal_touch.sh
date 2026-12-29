#!/system/bin/sh
# Thermal & Touch Profile (UEPP Temperature, 120Hz GameCube, Gyro, Display Idle, Touch IRQ 98)
# Usage: thermal_touch.sh <apply|reset|status> [core_dir]

CORE_DIR="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
CFG_DIR="${CORE_DIR}/vendor_configs"
. "${CORE_DIR}/scripts/lib.sh"

TEMP_XML_TARGET="/system/etc/uepp/plugins/com.ueppp.misc.temperature.Temperature/PD2362F_EX.xml"
GAMECUBE_PREFS="/data/data/com.vivo.gamecube/shared_prefs/game_cube_assistantui.xml"
GAMECUBE_PREFS_BAK="${STAGE_DIR}/game_cube_assistantui.xml.bak"
DISP_IDLE_NODE="/proc/displowpower/idletime"
DISP_IDLE_BAK="${STAGE_DIR}/dispidle.bak"

set_gamecube_bgmi_hz() {
    target_hz="$1"
    [ -f "$GAMECUBE_PREFS" ] || return 0
    am force-stop com.vivo.gamecube 2>/dev/null
    [ ! -f "$GAMECUBE_PREFS_BAK" ] && cp -f "$GAMECUBE_PREFS" "$GAMECUBE_PREFS_BAK" 2>/dev/null
    if grep -q "key_refresh_rate_in_game_com.pubg.imobile" "$GAMECUBE_PREFS" 2>/dev/null; then
        sed -i "s|<int name=\"key_refresh_rate_in_game_com.pubg.imobile\" value=\"[0-9]*\" />|<int name=\"key_refresh_rate_in_game_com.pubg.imobile\" value=\"${target_hz}\" />|" "$GAMECUBE_PREFS"
        echo "  [OK]   GameCube BGMI refresh rate = ${target_hz} Hz"
    fi
}

apply_thermal() {
    echo "[THERMAL 1/4] Mounting raised UEPP Temperature config..."
    stage_mount "${CFG_DIR}/Temperature_PD2362F_EX.xml" "$TEMP_XML_TARGET" u:object_r:uepp_etc_file:s0

    echo "[THERMAL 2/4] Setting GameCube BGMI refresh rate to 120 Hz..."
    set_gamecube_bgmi_hz 120

    echo "[THERMAL 3/4] Enabling Gyro Prediction, VIP Thread & Touch Rate settings..."
    settings put system vivo_game_gyro_data_prediction 1 2>/dev/null
    settings put global game_memc_request_touch_rate 1 2>/dev/null
    settings put global game_cube_vip_thread 1 2>/dev/null
    settings put secure game_cube_temper_control 0 2>/dev/null

    echo "[THERMAL 4/4] Tuning VTS sysfs, Display Idle & Touch SPI3 IRQ 98..."
    set_check "VTS game_mode" /sys/class/vts/vivo_ts/status/game_mode 1
    set_check "VTS high_rate" /sys/class/vts/vivo_ts/ic_ops/high_rate 1
    set_check "VTS game_state" /sys/class/vts/vivo_ts/ic_ops/game_state 1
    set_check "Touchscreen game_para_adjust" /sys/touchscreen/game_para_adjust 1
    if [ -f "$DISP_IDLE_NODE" ] && [ ! -f "$DISP_IDLE_BAK" ]; then
        cat "$DISP_IDLE_NODE" > "$DISP_IDLE_BAK" 2>/dev/null
    fi
    set_check "Display low-power idletime" "$DISP_IDLE_NODE" 1000
    set_irqs 2 98
    echo "  [OK]   Touch SPI3 IRQ 98 affinity -> 2 (eff: $(cat /proc/irq/98/effective_affinity_list 2>/dev/null))"
    echo "[OK] Thermal & Touch profile active."
}

reset_thermal() {
    echo "[THERMAL RESET 1/4] Unmounting UEPP Temperature config..."
    unstage_mount "$TEMP_XML_TARGET" Temperature_PD2362F_EX.xml

    echo "[THERMAL RESET 2/4] Restoring GameCube BGMI prefs..."
    if [ -f "$GAMECUBE_PREFS_BAK" ]; then
        am force-stop com.vivo.gamecube 2>/dev/null
        cp -f "$GAMECUBE_PREFS_BAK" "$GAMECUBE_PREFS" 2>/dev/null
        chown system:system "$GAMECUBE_PREFS" 2>/dev/null
        chmod 660 "$GAMECUBE_PREFS" 2>/dev/null
        rm -f "$GAMECUBE_PREFS_BAK" 2>/dev/null
        echo "  [OK]   Restored GameCube prefs from backup"
    else
        set_gamecube_bgmi_hz 60
    fi

    echo "[THERMAL RESET 3/4] Restoring Gyro Prediction, VIP Thread & Touch Rate settings..."
    settings put system vivo_game_gyro_data_prediction 0 2>/dev/null
    settings put global game_memc_request_touch_rate 0 2>/dev/null
    settings put global game_cube_vip_thread 0 2>/dev/null
    settings put secure game_cube_temper_control 1 2>/dev/null

    echo "[THERMAL RESET 4/4] Restoring VTS sysfs, Display Idle & Touch IRQ 98..."
    echo 0 > /sys/class/vts/vivo_ts/status/game_mode 2>/dev/null
    echo 0 > /sys/class/vts/vivo_ts/ic_ops/high_rate 2>/dev/null
    echo 0 > /sys/class/vts/vivo_ts/ic_ops/game_state 2>/dev/null
    echo 0 > /sys/touchscreen/game_para_adjust 2>/dev/null
    ORIG_IDLE=$(cat "$DISP_IDLE_BAK" 2>/dev/null || echo "34")
    rm -f "$DISP_IDLE_BAK" 2>/dev/null
    set_check "Display low-power idletime (stock)" "$DISP_IDLE_NODE" "$ORIG_IDLE"
    set_irqs 0-7 98
    echo "[OK] Thermal & Touch profile reverted to stock."
}

status_thermal() {
    echo "=== Thermal & Touch Profile ==="
    if mount | grep -q "$TEMP_XML_TARGET"; then
        echo "  Temp XML Mount : ACTIVE"
    else
        echo "  Temp XML Mount : STOCK"
    fi
    echo "  GameCube Hz    : $(grep 'key_refresh_rate_in_game_com.pubg.imobile' "$GAMECUBE_PREFS" 2>/dev/null | sed -n 's/.*value="\([0-9]*\)".*/\1/p')"
    echo "  Gyro Predict   : $(settings get system vivo_game_gyro_data_prediction 2>/dev/null)"
    echo "  Display Idle   : $(cat "$DISP_IDLE_NODE" 2>/dev/null)"
    echo "  IRQ 98 (eff)   : $(cat /proc/irq/98/effective_affinity_list 2>/dev/null)"
}

case "$1" in
    apply) apply_thermal ;;
    reset) reset_thermal ;;
    status) status_thermal ;;
esac
