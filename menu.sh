#!/bin/bash

# ================================
#  System Health Check Script
#  Logs stored in /var/log/sys_health.log
#  Supports:
#     - Menu mode
#     - Automated email mode (--email)
# ================================

LOG_FILE="/var/log/sys_health.log"
EMAIL="vaibhavcheif1399@gmail.com"

# Redirect all output to log file
exec >> $LOG_FILE 2>&1

# ------------------------
#  System Health Functions
# ------------------------

check_disk_usage() {
    echo "Checking disk usage..."
    df -h
}

monitor_services() {
    echo "Monitoring running services..."
    systemctl list-units --type=service --state=running
}

check_memory_usage() {
    echo "Checking memory usage..."
    free -m
}

check_cpu_usage() {
    echo "Checking CPU usage..."
    top -bn1 | grep "Cpu"
}

send_report() {
    REPORT="/tmp/sys_health_report.txt"
    echo "Generating system health report..."

    {
        echo "======================================="
        echo "        SYSTEM HEALTH REPORT"
        echo "======================================="
        echo "Generated on: $(date)"
        echo

        echo "------ Disk Usage ------"
        df -h
        echo

        echo "------ Running Services ------"
        systemctl list-units --type=service --state=running
        echo

        echo "------ Memory Usage ------"
        free -m
        echo

        echo "------ CPU Usage ------"
        top -bn1 | grep "Cpu"
        echo
    } > "$REPORT"

    echo "Sending report to $EMAIL ..."
    mail -s "System Health Report" "$EMAIL" < "$REPORT"
    echo "Report sent successfully!"
}

# ------------------------------------------
# Automated Mode (used by Cron with --email)
# ------------------------------------------

if [[ "$1" == "--email" ]]; then
    send_report
    exit 0
fi

# ------------------------
#     Interactive Menu
# ------------------------

while true; do
    echo "============================="
    echo "   System Health Check Menu"
    echo "============================="
    echo "1. Check Disk Usage"
    echo "2. Monitor Running Services"
    echo "3. Assess Memory Usage"
    echo "4. Evaluate CPU Usage"
    echo "5. Send Comprehensive Report"
    echo "6. Exit"
    read -p "Enter your choice: " choice

    case $choice in
        1) check_disk_usage ;;
        2) monitor_services ;;
        3) check_memory_usage ;;
        4) check_cpu_usage ;;
        5) send_report ;;
        6) echo "Exiting..."; exit 0 ;;
        *) echo "Invalid option. Please try again." ;;
    esac

    echo "Press Enter to continue..."
    read
done

