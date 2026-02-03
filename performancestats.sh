#!/bin/bash
# ---------------------------------------------
# Server Performance Statistics Script
# Author: Saquib Pasha
# Description: Analyze basic Linux server stats
# ---------------------------------------------

set -euo pipefail
IFS=$'\n\t'

# Colors
GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
CYAN="\e[36m"
RESET="\e[0m"

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=75
DISK_THRESHOLD=85

# ------------------ FUNCTIONS ------------------

print_header() {
    echo -e "${CYAN}"
    echo "------------------------------"
    echo "---Server Performance stats---"
    echo "------------------------------"
    echo -e "${RESET}"
}

print_uptime() {
    echo "------------------------"
    echo "---System Uptime Info---"
    echo "------------------------"
    uptime
    echo
}

print_cpu_usage() {
    echo "---------------------"
    echo "---Total CPU Usage---"
    echo "---------------------"

    CPU_IDLE=$(top -bn1 | grep "%Cpu(s)" | awk -F',' '{print $4}' | awk '{print $1}')
    CPU_USAGE=$(awk "BEGIN {print 100 - $CPU_IDLE}")

    echo "Usage: ${CPU_USAGE}%"

    if (( ${CPU_USAGE%.*} > CPU_THRESHOLD )); then
        echo -e "${RED}⚠ High CPU Usage!${RESET}"
    fi
    echo
}

print_memory_usage() {
    echo "------------------------"
    echo "---Total Memory Usage---"
    echo "------------------------"

    free -h | awk '
    NR==2 {
        total=$2; used=$3; free=$4;
        usedp=(used/total)*100;
        freep=(free/total)*100;
        printf "Total: %s\nUsed: %s (%.2f%%)\nFree: %s (%.2f%%)\n", total, used, usedp, free, freep
    }'
    echo
}

print_disk_usage() {
    echo "----------------------"
    echo "---Total Disk Usage---"
    echo "----------------------"

    df -h / | awk '
    NR==2 {
        printf "Total: %s\nUsed: %s (%s)\nFree: %s\n", $2, $3, $5, $4
    }'

    DISK_USED=$(df / | awk 'NR==2 {print $5}' | tr -d '%')
    if (( DISK_USED > DISK_THRESHOLD )); then
        echo -e "${RED}⚠ Disk usage is high!${RESET}"
    fi
    echo
}

print_top_memory() {
    echo "-------------------------------------"
    echo "---Top 5 Processes by Memory Usage---"
    echo "-------------------------------------"
    ps -eo user,pid,%mem,command --sort=-%mem | head -n 6
    echo
}

print_top_cpu() {
    echo "----------------------------------"
    echo "---Top 5 Processes by CPU Usage---"
    echo "----------------------------------"
    ps -eo user,pid,%cpu,command --sort=-%cpu | head -n 6
    echo
}

print_os_info() {
    echo "-------------"
    echo "---OS Info--- "
    echo "-------------"
    grep PRETTY_NAME /etc/os-release | cut -d= -f2
    echo
}

run_all() {
    print_header
    print_uptime
    print_cpu_usage
    print_memory_usage
    print_disk_usage
    print_top_memory
    print_top_cpu
    print_os_info
}

# ------------------ ARGUMENTS ------------------

case "${1:-all}" in
    --cpu) print_cpu_usage ;;
    --memory) print_memory_usage ;;
    --disk) print_disk_usage ;;
    --top) print_top_cpu; print_top_memory ;;
    --all) run_all ;;
    *)
        echo "Usage: $0 [--cpu | --memory | --disk | --top | --all]"
        exit 1
        ;;
esac
