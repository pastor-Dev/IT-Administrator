#!/usr/bin/env bash
# Organization System Administrator Dashboard - Ubuntu/Linux edition
# Save as admin_dashboard.sh, then run: chmod +x admin_dashboard.sh && ./admin_dashboard.sh

set -u

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$PROJECT_DIR"
REPORTDIR="${ROOT}/Reports"
LOGDIR="${ROOT}/Logs"
SCRIPTDIR="${ROOT}/Scripts"
LOG="${LOGDIR}/Admin_Operations.log"

mkdir -p "$REPORTDIR" "$LOGDIR" "$SCRIPTDIR"

HOST="$(hostname)"
USER_NAME="${USER:-$(id -un)}"

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }
stamp() { date '+%Y%m%d_%H%M%S'; }
log_action() { printf '[%s] %s\n' "$(timestamp)" "$1" >> "$LOG"; }
pause_screen() { echo; read -r -p "Press Enter to continue..." _; }
header() {
    clear 2>/dev/null || true
    printf '%s\n' "============================================================================"
    printf '          ORGANIZATION SYSTEM ADMINISTRATOR DASHBOARD (UBUNTU)\n'
    printf '   Host: %s   |   User: %s   |   Date: %s\n' "$HOST" "$USER_NAME" "$(date)"
    printf '%s\n' "============================================================================"
}

need_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Required command '$1' is not installed."
        echo "On Ubuntu, you can usually install it with: sudo apt install $2"
        return 1
    fi
}

system_audit() {
    header
    echo "[*] Running system performance audit..."
    log_action "Executed System Performance Audit"
    local report="${REPORTDIR}/${HOST}_Performance_$(stamp).txt"
    local csv="${REPORTDIR}/${HOST}_Performance_$(stamp).csv"

    {
        echo "=================================================="
        echo "UBUNTU SYSTEM PERFORMANCE AUDIT - $HOST"
        echo "Audit Time: $(date)"
        echo "=================================================="
        echo
        echo "[1/4] Operating System & Uptime"
        if [[ -r /etc/os-release ]]; then . /etc/os-release; echo "OS: ${PRETTY_NAME:-Linux}"; fi
        echo "Kernel: $(uname -sr)"
        echo "Last boot / uptime:"
        uptime -s 2>/dev/null || uptime
        uptime
        echo
        echo "[2/4] Disk Capacity"
        df -hT
        echo
        echo "[3/4] Memory & CPU"
        echo "CPU:"
        if command -v lscpu >/dev/null 2>&1; then lscpu | grep -E 'Model name|CPU\(s\):|Architecture' | head -n 5; else grep -m1 'model name' /proc/cpuinfo; fi
        echo
        free -h
        echo
        echo "[4/4] Top 10 Memory-Consuming Processes"
        ps -eo pid,comm,%mem,%cpu,rss --sort=-rss | head -n 11
    } > "$report" 2>&1

    {
        echo 'metric,value'
        printf '"hostname","%s"\n' "$HOST"
        printf '"timestamp","%s"\n' "$(date --iso-8601=seconds)"
        printf '"kernel","%s"\n' "$(uname -sr)"
        printf '"uptime","%s"\n' "$(uptime -p 2>/dev/null || uptime)"
        printf '"memory_total","%s"\n' "$(free -b | awk '/Mem:/ {print $2}')"
        printf '"memory_available","%s"\n' "$(free -b | awk '/Mem:/ {print $7}')"
        printf '"root_filesystem_used_percent","%s"\n' "$(df -P / | awk 'NR==2 {print $5}')"
    } > "$csv"

    echo "[+] Audit saved:"
    echo "    $report"
    echo "    $csv"
    pause_screen
}

network_scan() {
    header
    echo "[*] Showing this machine's network configuration and discovered neighbors..."
    log_action "Executed Network Configuration & Neighbor Discovery"
    local report="${REPORTDIR}/${HOST}_NetworkDevices_$(stamp).txt"

    {
        echo "UBUNTU NETWORK REPORT - $HOST"
        echo "Report Time: $(date)"
        echo "=========================================="
        echo
        echo "[1/4] IP Addresses"
        if command -v ip >/dev/null 2>&1; then
            ip -br address
        else
            hostname -I 2>/dev/null || true
        fi
        echo
        echo "[2/4] Routing Table"
        if command -v ip >/dev/null 2>&1; then
            ip route
        else
            route -n 2>/dev/null || true
        fi
        echo
        echo "[3/4] Listening and Established Connections"
        if command -v ss >/dev/null 2>&1; then
            ss -tunap
        else
            netstat -tunap 2>/dev/null || true
        fi
        echo
        echo "[4/4] ARP / Neighbor Table"
        if command -v ip >/dev/null 2>&1; then
            ip neigh
        elif [[ -r /proc/net/arp ]]; then
            cat /proc/net/arp
        fi
    } > "$report" 2>&1

    echo "[+] Network report saved:"
    echo "    $report"
    pause_screen
}

health_check() {
    header
    echo "[*] Running server health check..."
    log_action "Executed Server Health Check"
    local report="${REPORTDIR}/${HOST}_Health_$(stamp).log"

    {
        echo "UBUNTU SERVER HEALTH REPORT - $HOST"
        echo "Report Time: $(date)"
        echo "=========================================="
        echo
        echo "[1/4] Disk Capacity"
        df -h -x tmpfs -x devtmpfs -x squashfs
        echo
        echo "[2/4] Memory and Swap"
        free -h
        echo
        echo "[3/4] Critical Service Status"
        for service in NetworkManager systemd-resolved apache2 mariadb ssh; do
            if systemctl cat "$service" >/dev/null 2>&1; then
                printf '%-20s %s\n' "$service" "$(systemctl is-active "$service" 2>/dev/null)"
            fi
        done
        echo
        echo "[4/4] Recent System Errors"
        if command -v journalctl >/dev/null 2>&1; then
            journalctl -p 3..3 -n 20 --no-pager 2>/dev/null
        else
            echo "journalctl is not available."
        fi
    } > "$report" 2>&1

    echo "[+] Health report saved:"
    echo "    $report"
    pause_screen
}

user_audit() {
    header
    echo "[*] Running local account audit..."
    log_action "Executed Local Account Audit"
    local report="${REPORTDIR}/${HOST}_Users_$(stamp).txt"

    {
        echo "UBUNTU LOCAL ACCOUNT REPORT - $HOST"
        echo "Report Time: $(date)"
        echo "=========================================="
        echo
        echo "[1/3] Local Accounts"
        if command -v getent >/dev/null 2>&1; then
            getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1 "\t" $6 "\t" $7}'
        else
            awk -F: '$3 >= 1000 && $3 < 65534 {print $1 "\t" $6 "\t" $7}' /etc/passwd
        fi
        echo
        echo "[2/3] Currently Logged-In Users"
        who
        echo
        echo "[3/3] Most Recent Logins"
        if command -v last >/dev/null 2>&1; then
            last -n 20
        else
            echo "last is not available."
        fi
    } > "$report" 2>&1

    echo "[+] Account report saved:"
    echo "    $report"
    pause_screen
}

show_menu() {
    header
    echo "1. System performance audit"
    echo "2. Network configuration and devices"
    echo "3. Server health check"
    echo "4. Local account audit"
    echo "5. Exit"
    echo
}

main() {
    while true; do
        show_menu
        read -r -p "Select an option [1-5]: " choice
        case "$choice" in
            1) system_audit ;;
            2) network_scan ;;
            3) health_check ;;
            4) user_audit ;;
            5)
                echo "Exiting..."
                log_action "Exited Dashboard"
                exit 0
                ;;
            *)
                echo "Invalid choice."
                pause_screen
                ;;
        esac
    done
}

main