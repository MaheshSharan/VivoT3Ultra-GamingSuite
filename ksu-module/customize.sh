#!/system/bin/sh
SKIPUNZIP=0
MODID="t3_ultra_gaming_suite"

rm -f "/data/adb/modules/$MODID/remove" "/data/adb/modules/$MODID/disable" 2>/dev/null

ui_print "**********************************************"
ui_print "*     Vivo T3 Ultra Gaming Suite (v1.0.0)    *"
ui_print "*             Author: MaheshSharan           *"
ui_print "**********************************************"

# Disable/clean legacy split modules if migrating
for old_id in vivo_t3_ultra_pubg_lag_fix t3_ultra_thermal_touch_boost vivo_t3_ultra_gaming_test; do
    if [ -f "/data/adb/modules/$old_id/action.sh" ]; then
        sh "/data/adb/modules/$old_id/action.sh" reset >/dev/null 2>&1 || true
    fi
    rm -rf "/data/adb/modules/$old_id" "/data/adb/modules_update/$old_id" 2>/dev/null
done

export MODULE_HOT_INSTALL_REQUEST=true
export MODULE_HOT_RUN_SCRIPT=hotinstall.sh

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/action.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/hotinstall.sh" 0 0 0755
set_perm "$MODPATH/uninstall.sh" 0 0 0755
set_perm "$MODPATH/customize.sh" 0 0 0755
set_perm_recursive "$MODPATH/core/scripts" 0 0 0755 0755

# Auto-install bundled GameCube Unlocker APK if Android package manager is up
APK_SRC="$MODPATH/apks/t3-ultra-gamecube-unlocker.apk"
if [ -f "$APK_SRC" ]; then
    ui_print "- Installing GameCube Unlocker APK..."
    cp -f "$APK_SRC" /data/local/tmp/t3u_unlocker.apk 2>/dev/null
    chmod 644 /data/local/tmp/t3u_unlocker.apk 2>/dev/null
    if pm install -r /data/local/tmp/t3u_unlocker.apk >/dev/null 2>&1; then
        ui_print "  [OK] Installed GameCube Unlocker (enable in Vector -> scope: com.vivo.gamecube)"
    else
        ui_print "  [INFO] Install manually from $APK_SRC after boot"
    fi
    rm -f /data/local/tmp/t3u_unlocker.apk 2>/dev/null
fi

if [ "$KSU" = "true" ]; then
  nohup setsid sh -c '
    ID="'$MODID'"
    for i in $(seq 1 90); do
      rm -f "/data/adb/modules/$ID/remove" "/data/adb/modules/$ID/disable" 2>/dev/null
      if [ -f "/data/adb/modules/$ID/update" ]; then
        sleep 2
        if [ -d "/data/adb/modules_update/$ID" ]; then
          cp -af "/data/adb/modules_update/$ID/." "/data/adb/modules/$ID/" 2>/dev/null
          rm -rf "/data/adb/modules_update/$ID"
        fi
        rm -f "/data/adb/modules/$ID/update"
        exit 0
      fi
      sleep 1
    done' >/dev/null 2>&1 &
fi
