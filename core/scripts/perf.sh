#!/system/bin/sh
# Performance Profile (PowerHAL, CPU/GPU/DRAM, Scheduler, C-states, VM, UFS, GPU+Display IRQs)
# Usage: perf.sh <apply|reset|status> [core_dir]

CORE_DIR="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
CFG_DIR="${CORE_DIR}/vendor_configs"
. "${CORE_DIR}/scripts/lib.sh"

apply_perf() {
    echo "[PERF 1/6] Staging vendor & PowerHAL configs..."
    stage_mount "${CFG_DIR}/power_app_cfg.xml" /vendor/etc/power_app_cfg.xml u:object_r:vendor_configs_file:s0
    stage_mount "${CFG_DIR}/powercontable.xml" /vendor/etc/powercontable.xml u:object_r:vendor_configs_file:s0
    stage_mount "${CFG_DIR}/powerscntbl.xml" /vendor/etc/powerscntbl.xml u:object_r:vendor_configs_file:s0
    stage_mount "${CFG_DIR}/vperfmaps.xml" /vendor/etc/vperf/vperfmaps.xml u:object_r:vendor_configs_file:s0
    stage_mount "${CFG_DIR}/PD2362F_EX.xml" /system/etc/uepp/plugins/com.ueppp.misc.temperature.ThermalTypeConfig/PD2362F_EX.xml u:object_r:uepp_etc_file:s0
    stage_mount "${CFG_DIR}/GfxDDC_default.xml" /system/etc/uepp/plugins/com.ueppp.graphic.dpi.GfxDDC/default.xml u:object_r:uepp_etc_file:s0
    stage_mount "${CFG_DIR}/app32_hbt_default_config.xml" /system/etc/app32_hbt_default_config.xml u:object_r:system_file:s0
    stage_mount "${CFG_DIR}/wifi_game_config.xml" /system/etc/wifi/wifi_game_config.xml u:object_r:system_file:s0
    stage_mount "${CFG_DIR}/zygote_default_config.xml" /system/etc/zygote_default_config.xml u:object_r:system_file:s0

    echo "[PERF 2/6] Locking CPU frequencies (1.80 / 2.90 / 3.00 GHz)..."
    chmod 664 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq 2>/dev/null
    echo 1800000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq 2>/dev/null
    echo 2900000 > /sys/devices/system/cpu/cpufreq/policy4/scaling_max_freq 2>/dev/null
    echo 3000000 > /sys/devices/system/cpu/cpufreq/policy7/scaling_max_freq 2>/dev/null
    chmod 444 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq 2>/dev/null

    echo "[PERF 3/6] Suspending OEM throttling & reloading patched PowerHAL..."
    pm disable-user --user 0 com.vivo.sps 2>/dev/null
    killall -9 vendor.mediatek.hardware.mtkpower_applist-service.mediatek vendor.mediatek.hardware.mtkpower@1.0-service vendor.vivo.hardware.vperf@1.0-service 2>/dev/null
    stop fpsgo 2>/dev/null
    sleep 1

    echo "[PERF 4/6] Tuning scheduler, cpuidle, VM, UFS & IRQs..."
    set_check "CPU7 min_cpus" /sys/devices/system/cpu/cpu7/core_ctl/min_cpus 1
    set_check "top-app uclamp.min" /dev/cpuctl/top-app/cpu.uclamp.min 30.00
    set_check "top-app latency_sensitive" /dev/cpuctl/top-app/cpu.uclamp.latency_sensitive 1
    echo 40.00 > /dev/cpuctl/background/cpu.uclamp.max 2>/dev/null
    echo 30000 > /sys/devices/system/cpu/cpufreq/policy4/sugov_ext/down_rate_limit_us 2>/dev/null
    echo 30000 > /sys/devices/system/cpu/cpufreq/policy7/sugov_ext/down_rate_limit_us 2>/dev/null
    set_check "Task Turbo feats" /sys/module/task_turbo/parameters/feats 15
    echo 0 > /proc/sys/kernel/sched_energy_aware 2>/dev/null
    echo 0 > /proc/sys/kernel/sched_schedstats 2>/dev/null
    echo 256 > /proc/sys/kernel/sched_util_clamp_min_rt_default 2>/dev/null
    echo teo > /sys/devices/system/cpu/cpuidle/current_governor 2>/dev/null
    set_cpuidle_deep 1

    setprop vendor.sys.vm.swappiness 40 2>/dev/null
    echo 40 > /proc/sys/vm/swappiness 2>/dev/null
    echo 0 > /proc/sys/vm/page-cluster 2>/dev/null
    echo 15 > /proc/sys/vm/watermark_scale_factor 2>/dev/null
    echo 50 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
    echo 7 > /sys/kernel/mm/lru_gen/enabled 2>/dev/null

    for blk in sda sdb; do
        echo mq-deadline > "/sys/block/${blk}/queue/scheduler" 2>/dev/null
        echo 96 > "/sys/block/${blk}/queue/nr_requests" 2>/dev/null
        echo 0 > "/sys/block/${blk}/queue/iostats" 2>/dev/null
        echo 2 > "/sys/block/${blk}/queue/rq_affinity" 2>/dev/null
    done
    echo 512 > /sys/block/sda/queue/read_ahead_kb 2>/dev/null

    set_irqs 4-6 172 173 174
    set_irqs 1-3 200 201 202 203 204 205 206 207 234 263
    echo 1 > /proc/sys/net/ipv4/tcp_low_latency 2>/dev/null

    echo "[PERF 5/6] Locking GPU OPP 4 (1000/981 MHz), 11/11 cores & DRAM 6.4 Gbps..."
    echo 1 > /sys/module/ged/parameters/boost_gpu_enable 2>/dev/null
    echo 1 > /sys/module/ged/parameters/ged_smart_boost 2>/dev/null
    echo 0 > /sys/kernel/ged/hal/dcs_mode 2>/dev/null
    echo always_on > /sys/class/misc/mali0/device/power_policy 2>/dev/null
    echo 4 > /proc/gpufreqv2/fix_target_opp_index 2>/dev/null
    set_check "DRAM min_freq" /sys/class/devfreq/mtk-dvfsrc-devfreq/min_freq 6400000000
    echo 0 > /sys/kernel/fpsgo/common/fpsgo_enable 2>/dev/null
    echo 0 > /sys/kernel/fpsgo/common/force_onoff 2>/dev/null
    echo 0 > /sys/kernel/ged/hal/fw_idle 2>/dev/null
    device_config put game android.os.adpf_prefer_power_efficiency false 2>/dev/null
    cmd thermalservice override-status 0 2>/dev/null

    echo "[PERF 6/6] Halting hardware thermal daemons..."
    stop thermal_core 2>/dev/null
    stop thermald 2>/dev/null
    stop vendor.thermal-hal-2-0.mtk 2>/dev/null
    stop vivo-vperf-hal-1-0 2>/dev/null
    stop vendor.vivoperfservice 2>/dev/null
    setprop ctl.interface_stop android.hardware.thermal@2.0::IThermal/default 2>/dev/null
    setprop ctl.interface_stop vendor.vivo.hardware.vperf@1.0::IVPerf/default 2>/dev/null
    for d in /sys/class/thermal/cooling_device*; do
        [ -f "$d/cur_state" ] && echo 0 > "$d/cur_state" 2>/dev/null
    done
    echo "[OK] Performance profile active."
}

reset_perf() {
    echo "[PERF RESET 1/4] Reverting vendor & PowerHAL bind mounts..."
    unstage_mount /vendor/etc/power_app_cfg.xml power_app_cfg.xml
    unstage_mount /vendor/etc/powercontable.xml powercontable.xml
    unstage_mount /vendor/etc/powerscntbl.xml powerscntbl.xml
    unstage_mount /vendor/etc/vperf/vperfmaps.xml vperfmaps.xml
    unstage_mount /system/etc/uepp/plugins/com.ueppp.misc.temperature.ThermalTypeConfig/PD2362F_EX.xml PD2362F_EX.xml
    unstage_mount /system/etc/uepp/plugins/com.ueppp.graphic.dpi.GfxDDC/default.xml GfxDDC_default.xml
    unstage_mount /system/etc/app32_hbt_default_config.xml app32_hbt_default_config.xml
    unstage_mount /system/etc/wifi/wifi_game_config.xml wifi_game_config.xml
    unstage_mount /system/etc/zygote_default_config.xml zygote_default_config.xml

    echo "[PERF RESET 2/4] Restoring stock CPU frequencies & core_ctl..."
    chmod 664 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq 2>/dev/null
    echo 1200000 > /sys/devices/system/cpu/cpufreq/policy0/scaling_max_freq 2>/dev/null
    echo 1600000 > /sys/devices/system/cpu/cpufreq/policy4/scaling_max_freq 2>/dev/null
    echo 1800000 > /sys/devices/system/cpu/cpufreq/policy7/scaling_max_freq 2>/dev/null
    chmod 444 /sys/devices/system/cpu/cpufreq/policy*/scaling_max_freq 2>/dev/null
    echo 0 > /sys/devices/system/cpu/cpu7/core_ctl/min_cpus 2>/dev/null

    echo "[PERF RESET 3/4] Restoring SPS, PowerHAL, scheduler, VM, UFS & IRQs..."
    pm enable com.vivo.sps 2>/dev/null
    killall -9 vendor.mediatek.hardware.mtkpower_applist-service.mediatek vendor.mediatek.hardware.mtkpower@1.0-service vendor.vivo.hardware.vperf@1.0-service 2>/dev/null

    echo 0 > /dev/cpuctl/top-app/cpu.uclamp.min 2>/dev/null
    echo 0 > /dev/cpuctl/top-app/cpu.uclamp.latency_sensitive 2>/dev/null
    echo max > /dev/cpuctl/background/cpu.uclamp.max 2>/dev/null
    echo 1000 > /sys/devices/system/cpu/cpufreq/policy4/sugov_ext/down_rate_limit_us 2>/dev/null
    echo 1000 > /sys/devices/system/cpu/cpufreq/policy7/sugov_ext/down_rate_limit_us 2>/dev/null
    echo 0 > /sys/module/task_turbo/parameters/feats 2>/dev/null
    echo 1 > /proc/sys/kernel/sched_energy_aware 2>/dev/null
    echo 1 > /proc/sys/kernel/sched_schedstats 2>/dev/null
    echo 0 > /proc/sys/kernel/sched_util_clamp_min_rt_default 2>/dev/null
    set_cpuidle_deep 0
    echo menu > /sys/devices/system/cpu/cpuidle/current_governor 2>/dev/null

    setprop vendor.sys.vm.swappiness 60 2>/dev/null
    echo 60 > /proc/sys/vm/swappiness 2>/dev/null
    echo 3 > /proc/sys/vm/page-cluster 2>/dev/null
    echo 48 > /proc/sys/vm/watermark_scale_factor 2>/dev/null
    echo 100 > /proc/sys/vm/vfs_cache_pressure 2>/dev/null
    echo 0 > /sys/kernel/mm/lru_gen/enabled 2>/dev/null

    for blk in sda sdb; do
        echo vkyber > "/sys/block/${blk}/queue/scheduler" 2>/dev/null || echo mq-deadline > "/sys/block/${blk}/queue/scheduler" 2>/dev/null
        echo 96 > "/sys/block/${blk}/queue/nr_requests" 2>/dev/null
        echo 1 > "/sys/block/${blk}/queue/iostats" 2>/dev/null
        echo 1 > "/sys/block/${blk}/queue/rq_affinity" 2>/dev/null
    done
    echo 128 > /sys/block/sda/queue/read_ahead_kb 2>/dev/null

    set_irqs 0-7 172 173 174 200 201 202 203 204 205 206 207 234 263
    echo 0 > /proc/sys/net/ipv4/tcp_low_latency 2>/dev/null

    echo "[PERF RESET 4/4] Restoring GPU, DRAM & thermal daemons..."
    device_config put game android.os.adpf_prefer_power_efficiency true 2>/dev/null
    echo 1 > /sys/kernel/ged/hal/fw_idle 2>/dev/null
    cmd thermalservice reset 2>/dev/null
    echo 0 > /sys/module/ged/parameters/boost_gpu_enable 2>/dev/null
    echo 0 > /sys/module/ged/parameters/ged_smart_boost 2>/dev/null
    echo 64 > /sys/kernel/ged/hal/dcs_mode 2>/dev/null
    echo coarse_demand > /sys/class/misc/mali0/device/power_policy 2>/dev/null
    echo -1 > /proc/gpufreqv2/fix_target_opp_index 2>/dev/null
    echo 800000000 > /sys/class/devfreq/mtk-dvfsrc-devfreq/min_freq 2>/dev/null
    echo 0 > /sys/kernel/fpsgo/common/fpsgo_enable 2>/dev/null
    echo 0 > /sys/kernel/fpsgo/common/force_onoff 2>/dev/null

    start fpsgo 2>/dev/null
    start thermal_core 2>/dev/null
    start thermald 2>/dev/null
    start vendor.thermal-hal-2-0.mtk 2>/dev/null
    start vivo-vperf-hal-1-0 2>/dev/null
    start vendor.vivoperfservice 2>/dev/null
    echo "[OK] Performance profile reverted to stock."
}

status_perf() {
    echo "=== Performance Profile ==="
    echo "  GPU OPP        : $(cat /proc/gpufreqv2/fix_target_opp_index 2>/dev/null)"
    echo "  DRAM min_freq  : $(cat /sys/class/devfreq/mtk-dvfsrc-devfreq/min_freq 2>/dev/null)"
    echo "  Task Turbo     : $(cat /sys/module/task_turbo/parameters/feats 2>/dev/null)"
    echo "  CPU7 min_cpus  : $(cat /sys/devices/system/cpu/cpu7/core_ctl/min_cpus 2>/dev/null)"
    echo "  uclamp.min     : $(cat /dev/cpuctl/top-app/cpu.uclamp.min 2>/dev/null)"
    echo "  cpuidle gov    : $(cat /sys/devices/system/cpu/cpuidle/current_governor 2>/dev/null)"
    echo "  sda sched/nr   : $(cat /sys/block/sda/queue/scheduler 2>/dev/null) / $(cat /sys/block/sda/queue/nr_requests 2>/dev/null)"
}

case "$1" in
    apply) apply_perf ;;
    reset) reset_perf ;;
    status) status_perf ;;
esac
