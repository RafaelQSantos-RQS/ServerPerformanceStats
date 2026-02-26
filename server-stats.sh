#!/bin/bash

set -euo pipefail

readonly SCRIPT_NAME="server-stats.sh"
readonly MAX_PROCESSES=5

function check_dependencies() {
	local deps=("awk" "free" "df" "ps" "uptime")
	for cmd in "${deps[@]}"; do
		if ! command -v "$cmd" &>/dev/null; then
			echo "Error: Required command '$cmd' not found" >&2
			exit 1
		fi
	done
}

function get_os_info() {
	printf "========== OS Info ==========\n"
	if [[ -f /etc/os-release ]]; then
		. /etc/os-release
		printf "OS: %s %s\n" "$NAME" "$VERSION"
	elif [[ -f /etc/lsb-release ]]; then
		. /etc/lsb-release
		printf "OS: %s %s\n" "$DISTRIB_DESCRIPTION" "$DISTRIB_RELEASE"
	else
		printf "OS: Unknown\n"
	fi
	printf "Kernel: %s\n" "$(uname -r)"
}

function get_uptime_info() {
	printf "\n========== Uptime ==========\n"
	uptime -p 2>/dev/null || uptime
}

function get_load_average() {
	printf "\n========== Load Average ==========\n"
	local load
	load=$(uptime | awk -F'load average:' '{print $2}')
	printf "Load (1m, 5m, 15m):%s\n" "$load"
}

function get_cpu_usage() {
	printf "\n========== CPU Usage ==========\n"

	local cpu_line
	cpu_line=$(head -1 /proc/stat | sed 's/cpu\s*//')

	local user nice system idle iowait irq softirq steal guest guest_nice
	read -r user nice system idle iowait irq softirq steal guest guest_nice <<<"$cpu_line"

	local total_idle=$((idle + iowait))
	local total_time=$((user + nice + system + idle + iowait + irq + softirq + steal))

	local cpu_percent
	if [[ -n "${cpu_last_total:-}" ]]; then
		local total_diff=$((total_time - cpu_last_total))
		local idle_diff=$((total_idle - cpu_last_idle))
		if ((total_diff > 0)); then
			cpu_percent=$(awk "BEGIN {printf \"%.2f\", 100 * ($total_diff - $idle_diff) / $total_diff}")
		else
			cpu_percent="0.00"
		fi
	else
		cpu_percent="N/A (first run)"
	fi

	export cpu_last_total=$total_time
	export cpu_last_idle=$total_idle

	printf "Total CPU Usage: %s%%\n" "$cpu_percent"

	local cpu_count
	cpu_count=$(nproc 2>/dev/null || grep -c ^processor /proc/cpuinfo)
	printf "CPU Count: %s\n" "$cpu_count"
}

function get_memory_usage() {
	printf "\n========== Memory Usage ==========\n"
	local total used free available

	total=$(free -b | awk 'NR==2 {print $2}')
	used=$(free -b | awk 'NR==2 {print $3}')
	free=$(free -b | awk 'NR==2 {print $4}')
	available=$(free -b | awk 'NR==2 {print $7}')

	local used_percent available_percent
	used_percent=$(awk "BEGIN {printf \"%.2f\", $used * 100 / $total}")
	available_percent=$(awk "BEGIN {printf \"%.2f\", $available * 100 / $total}")

	printf "Total Memory: %s\n" "$(format_bytes "$total")"
	printf "Used: %s (%s%%)\n" "$(format_bytes "$used")" "$used_percent"
	printf "Free: %s (%s%%)\n" "$(format_bytes "$free")" "$available_percent"
	printf "Available: %s (%s%%)\n" "$(format_bytes "$available")" "$available_percent"
}

function get_disk_usage() {
	printf "\n========== Disk Usage ==========\n"
	df -h / | awk 'NR==1 {printf "%-12s %-10s %-10s %-10s %-6s\n", $1, $2, $3, $4, $5} 
                 NR==2 {printf "%-12s %-10s %-10s %-10s %-6s\n", $1, $2, $3, $4, $5}'
}

function get_top_cpu_processes() {
	printf "\n========== Top %d Processes by CPU ==========\n" "$MAX_PROCESSES"
	printf "%-10s %-10s %-10s %-30s\n" "PID" "CPU%" "MEM%" "COMMAND"
	set +o pipefail
	ps aux --sort=-%cpu | tail -n +2 | head -n "$MAX_PROCESSES" |
		awk '{printf "%-10s %-10s %-10s %-30s\n", $2, $3, $4, $11}' 2>/dev/null
	set -o pipefail
}

function get_top_memory_processes() {
	printf "\n========== Top %d Processes by Memory ==========\n" "$MAX_PROCESSES"
	printf "%-10s %-10s %-10s %-30s\n" "PID" "CPU%" "MEM%" "COMMAND"
	set +o pipefail
	ps aux --sort=-%mem | tail -n +2 | head -n "$MAX_PROCESSES" |
		awk '{printf "%-10s %-10s %-10s %-30s\n", $2, $3, $4, $11}' 2>/dev/null
	set -o pipefail
}

function get_logged_in_users() {
	printf "\n========== Logged In Users ==========\n"
	who || printf "No users logged in\n"
}

function get_failed_logins() {
	printf "\n========== Failed Login Attempts ==========\n"
	local failed_count
	if [[ -f /var/log/btmp ]]; then
		set +o pipefail
		failed_count=$(who -a /var/log/btmp 2>/dev/null | wc -l)
		failed_count=${failed_count:-0}
		set -o pipefail
		printf "Failed logins (btmp): %s\n" "$failed_count"
	else
		printf "Failed logins: Unable to read /var/log/btmp\n"
	fi

	if [[ -f /var/log/auth.log ]]; then
		set +o pipefail
		local last_failed
		last_failed=$(tail -n 50 /var/log/auth.log 2>/dev/null | grep -c "Failed password")
		last_failed=${last_failed:-0}
		set -o pipefail
		printf "Recent failed attempts (last 50 lines): %s\n" "$last_failed"
	elif [[ -f /var/log/secure ]]; then
		set +o pipefail
		local last_failed
		last_failed=$(tail -n 50 /var/log/secure 2>/dev/null | grep -c "Failed password")
		last_failed=${last_failed:-0}
		set -o pipefail
		printf "Recent failed attempts (last 50 lines): %s\n" "$last_failed"
	fi
}

function format_bytes() {
	local bytes=$1
	if [[ -z "$bytes" ]]; then
		printf "N/A"
		return
	fi

	local gb mb kb
	gb=$(awk "BEGIN {printf \"%.2f\", $bytes/1073741824}")
	mb=$(awk "BEGIN {printf \"%.2f\", $bytes/1048576}")
	kb=$(awk "BEGIN {printf \"%.2f\", $bytes/1024}")

	if awk "BEGIN {$bytes >= 1073741824}"; then
		printf "%s GB" "$gb"
	elif awk "BEGIN {$bytes >= 1048576}"; then
		printf "%s MB" "$mb"
	elif awk "BEGIN {$bytes >= 1024}"; then
		printf "%s KB" "$kb"
	else
		printf "%d B" "$bytes"
	fi
}

function main() {
	printf "========================================\n"
	printf "     Server Performance Statistics     \n"
	printf "========================================\n"

	check_dependencies

	get_os_info
	get_uptime_info
	get_load_average
	get_cpu_usage
	get_memory_usage
	get_disk_usage
	get_top_cpu_processes
	get_top_memory_processes
	get_logged_in_users
	get_failed_logins

	printf "\n========================================\n"
	printf "           Report Complete              \n"
	printf "========================================\n"
}

main "$@"
