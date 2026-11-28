#!/system/bin/sh
MODDIR=${0%/*}

# Ensure WLAN module is loaded
if ! lsmod | grep -q wlan; then
    insmod "$MODDIR/wlan.ko" 2>/dev/null
fi

# Set ZRAM comp_algorithm to LZ4 safely without swapoff
if [ -f /sys/block/zram0/comp_algorithm ]; then
    if ! grep -q '\[lz4\]' /sys/block/zram0/comp_algorithm; then
        echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null || true
    fi
fi

# Wait for boot completion
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done
sleep 3

# Runtime CPU, scheduler, and UFS tuning is handled solely by /data/adb/service.d/mystic-tune.sh
