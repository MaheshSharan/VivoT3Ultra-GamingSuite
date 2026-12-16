#!/system/bin/sh
# Full revert on KernelSU module uninstall
MODDIR=${0%/*}
if [ -f "$MODDIR/action.sh" ]; then
    sh "$MODDIR/action.sh" reset >/dev/null 2>&1 || true
fi
pm uninstall com.maheshsharan.gamecubehook >/dev/null 2>&1 || true
rm -rf /data/local/tmp/t3u_suite_stage 2>/dev/null
exit 0
