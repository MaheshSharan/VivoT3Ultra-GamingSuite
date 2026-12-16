#!/system/bin/sh
# Shared helpers for Vivo T3 Ultra Gaming Suite (PD2362F_EX)

STAGE_DIR="/data/local/tmp/t3u_suite_stage"
mkdir -p "$STAGE_DIR" 2>/dev/null

stage_mount() {
    src="$1"; dst="$2"; ctx="$3"
    base="${src##*/}"
    [ -f "$src" ] || return 1
    cp -f "$src" "${STAGE_DIR}/${base}" 2>/dev/null
    chmod 644 "${STAGE_DIR}/${base}" 2>/dev/null
    [ -n "$ctx" ] && chcon "$ctx" "${STAGE_DIR}/${base}" 2>/dev/null
    umount "$dst" 2>/dev/null
    mount --bind "${STAGE_DIR}/${base}" "$dst" 2>/dev/null
}

unstage_mount() {
    dst="$1"; base="$2"
    umount "$dst" 2>/dev/null
    rm -f "${STAGE_DIR}/${base}" 2>/dev/null
}

set_check() {
    desc="$1"; path="$2"; val="$3"
    if echo "$val" > "$path" 2>/dev/null && [ "$(cat "$path" 2>/dev/null)" = "$val" ]; then
        echo "  [OK]   $desc = $val"
    else
        echo "  [INFO] $desc -> $val (readback: $(cat "$path" 2>/dev/null))"
    fi
}

set_cpuidle_deep() {
    val="$1"
    for cpu in /sys/devices/system/cpu/cpu[0-7]; do
        for s in 3 4 5 6 7 8; do
            [ -f "$cpu/cpuidle/state${s}/disable" ] && echo "$val" > "$cpu/cpuidle/state${s}/disable" 2>/dev/null
        done
    done
}

set_irqs() {
    mask="$1"; shift
    for irq in "$@"; do
        [ -w "/proc/irq/${irq}/smp_affinity_list" ] && echo "$mask" > "/proc/irq/${irq}/smp_affinity_list" 2>/dev/null
    done
}
