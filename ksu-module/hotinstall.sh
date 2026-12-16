#!/system/bin/sh
MODDIR=${0%/*}
rm -f "$MODDIR/remove" "$MODDIR/disable" "$MODDIR/update" 2>/dev/null
exit 0
