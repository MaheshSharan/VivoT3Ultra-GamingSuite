#!/system/bin/sh
# Unified KernelSU Action & WebUI executor
# Supports: all | apply | perf | thermal | reset | reset-perf | reset-thermal | status

MODDIR=${0%/*}
[ -z "$MODDIR" ] && MODDIR="/data/adb/modules/t3_ultra_gaming_suite"
CORE_DIR="$MODDIR/core"
STATE_PERF="$MODDIR/.state_perf"
STATE_THERMAL="$MODDIR/.state_thermal"
STATE_ALL="$MODDIR/.boost_state"

sync_global_state() {
    p=$(cat "$STATE_PERF" 2>/dev/null || echo "0")
    t=$(cat "$STATE_THERMAL" 2>/dev/null || echo "0")
    if [ "$p" = "1" ] || [ "$t" = "1" ]; then
        echo "1" > "$STATE_ALL"
    else
        echo "0" > "$STATE_ALL"
    fi
}

case "$1" in
    all|apply)
        sh "$CORE_DIR/scripts/perf.sh" apply "$CORE_DIR" && echo "1" > "$STATE_PERF"
        sh "$CORE_DIR/scripts/thermal_touch.sh" apply "$CORE_DIR" && echo "1" > "$STATE_THERMAL"
        sync_global_state
        ;;
    perf)
        sh "$CORE_DIR/scripts/perf.sh" apply "$CORE_DIR" && echo "1" > "$STATE_PERF"
        sync_global_state
        ;;
    thermal)
        sh "$CORE_DIR/scripts/thermal_touch.sh" apply "$CORE_DIR" && echo "1" > "$STATE_THERMAL"
        sync_global_state
        ;;
    reset)
        sh "$CORE_DIR/scripts/thermal_touch.sh" reset "$CORE_DIR" && echo "0" > "$STATE_THERMAL"
        sh "$CORE_DIR/scripts/perf.sh" reset "$CORE_DIR" && echo "0" > "$STATE_PERF"
        sync_global_state
        ;;
    reset-perf)
        sh "$CORE_DIR/scripts/perf.sh" reset "$CORE_DIR" && echo "0" > "$STATE_PERF"
        sync_global_state
        ;;
    reset-thermal)
        sh "$CORE_DIR/scripts/thermal_touch.sh" reset "$CORE_DIR" && echo "0" > "$STATE_THERMAL"
        sync_global_state
        ;;
    status)
        p=$(cat "$STATE_PERF" 2>/dev/null || echo "0")
        t=$(cat "$STATE_THERMAL" 2>/dev/null || echo "0")
        echo "PERF_STATE=$p"
        echo "THERMAL_STATE=$t"
        sh "$CORE_DIR/scripts/perf.sh" status "$CORE_DIR"
        sh "$CORE_DIR/scripts/thermal_touch.sh" status "$CORE_DIR"
        ;;
    *)
        CUR=$(cat "$STATE_ALL" 2>/dev/null || echo "0")
        if [ "$CUR" = "1" ]; then
            sh "$0" reset
        else
            sh "$0" all
        fi
        ;;
esac
