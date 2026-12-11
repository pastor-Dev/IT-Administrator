#!/bin/bash
# Enterprise Server Health & Log Monitor (Ubuntu version)
LOGFILE="ServerHealth_$(date +%Y-%m-%d).log"

echo "==============================================" >> "$LOGFILE"
echo "HEALTH CHECK EXECUTED AT $(date +%T) ON $(date +%F)" >> "$LOGFILE"
echo "==============================================" >> "$LOGFILE"

echo "[1/3] Checking Logical Disk Free Space..."
echo "--- DISK SPACE ---" >> "$LOGFILE"
df -h -x tmpfs -x devtmpfs -x squashfs >> "$LOGFILE"

echo "[2/3] Checking Critical Service Status (DHCP client, DNS resolver, web, database)..."
echo "--- CRITICAL SERVICES ---" >> "$LOGFILE"
for s in NetworkManager systemd-resolved apache2 mariadb; do
    echo "$s: $(systemctl is-active $s)" >> "$LOGFILE"
done

echo "[3/3] Checking Last 5 System Errors from the Journal..."
echo "--- RECENT SYSTEM ERRORS ---" >> "$LOGFILE"
journalctl -p 3..3 -n 5 -r --no-pager >> "$LOGFILE"

echo
echo "[+] Health audit complete. Report saved to $LOGFILE"