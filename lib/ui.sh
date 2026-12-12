declare -r YELLOW=$'\e[33m'
declare -r RED=$'\e[31m'
declare -r GREEN=$'\e[32m'
declare -r BLUE=$'\e[34m'
declare -r RESET=$'\e[0m'
declare -r UI_HEADER=$'\e[36m'
declare -r UI_PROMPT=$'\e[38;2;255;191;71m'

ui_print_intro() {
    printf "${UI_HEADER}"
    printf "\nGRAVITY OS v0.4.2\n"
    printf "Copyright 2184 — Gravity Systems\n"
    printf "${RESET}"
    printf "\n"
    sleep 1.5
    printf "[ ${GREEN}OK${RESET} ] Kernel initialized\n"
    sleep 0.5
    printf "[ ${GREEN}OK${RESET} ] Memory controller\n"
    sleep 0.5
    printf "[ ${YELLOW}HUNG${RESET} ] Backup system \n"
    sleep 0.5
    printf "[ ${GREEN}OK${RESET} ] Monitoring unit\n"
    sleep 0.5
    printf "[ ${RED}FAIL${RESET} ] Storage controller\n"
    sleep 1

    printf "[ ${RED}FAIL${RESET} ] Archive service\n"
    sleep 1
    printf "[ ${YELLOW}WARN${RESET} ] Resource exhaustion detected\n"
    sleep 0.3

    printf "${UI_HEADER}"
    printf "\nEmergency recovery shell initialized.\n"
    printf "Type 'help' for available commands.\n"
    printf "${RESET}"
    printf "\n"
    sleep 0.3
}

ui_print_outro() {
    printf "${UI_HEADER}"
    printf "\n"
    printf "Exiting recovery shell.\n"
    printf "\n"
    printf "${RESET}"
}

ui_print_help() {
    printf "\n"
    echo "Available commands:"
    echo "  ps          - List running processes"
    echo "  free        - Show memory usage"
    echo "  kill <PID>  - Kill a process by PID"
    echo "  start <PID> - Start a process by PID"
    echo "  disk        - Manage storage (see 'disk help')"
    echo "  logs        - Manage system logs (see 'logs help')"
    echo "  archive     - Manage the protected archive (see 'archive help')"
    echo "  ls [DIR]    - List files and directories within the mounted archive"
    echo "  cat <file>  - Display file contents within the mounted archive"
    echo "  help        - Show this help message"
    echo "  clear       - Clear the screen"
    echo "  exit        - Exit the shell"
    printf "\n"
}

ui_print_storage_help() {
    printf "\n"
    echo "Available disk commands:"
    echo "  disk help               - Show this help message"
    echo "  disk scan               - Scan storage blocks"
    echo "  disk read <ID>          - Read a storage block"
    echo "  disk recover <ID> <KEY> - Recover a corrupted storage block with recovery key"
    printf "\n"
}

ui_print_logs_help() {
    printf "\n"
    echo "Available logs commands:"
    echo "  logs help               - Show this help message"
    echo "  logs                    - Show full logs"
    echo "  logs filter <KEYWORD>   - Filter logs by keyword"
    echo "  logs summary            - Show a summary of logs"
    printf "\n"
}

ui_print_archive_help() {
    printf "\n"
    echo "Available archive commands:"
    echo "  archive help            - Show this help message"
    echo "  archive status          - Show the current status of the archive"
    echo "  archive unlock <KEY>    - Unlock the protected archive using an authentication key"
    echo "  archive lock            - Lock the protected archive"
    printf "\n"
}

ui_get_shell() {
    echo -n "${UI_PROMPT}recovery@gravity:~$ ${RESET}"
}

ui_print_processes() {
    declare -n names="$1"
    declare -n memory="$2"
    declare -n status="$3"
    declare -n _total_memory="$4"
    declare -i _used_memory="$5"
    printf "\n"
    printf "${UI_HEADER}"
    printf "%-6s %-16s %-8s %s\n" "PID" "NAME" "RAM" "STATUS"
    printf "${RESET}"
    for pid in $(printf '%s\n' "${!names[@]}" | sort -n); do
        local status_color
        case "${status[$pid]}" in
            RUNNING) status_color=$GREEN ;;
            HUNG|STOPPED) status_color=$RED ;;
            UNRESPONSIVE) status_color=$YELLOW ;;
            *) status_color= ;;
        esac
        printf "%-6s %-16s %-8s %s\n" \
            "$pid" \
            "${names[$pid]}" \
            "${memory[$pid]}" \
            "${status_color}${status[$pid]}${RESET}"
        sleep "0.$((RANDOM % 3 + 1))"
    done
    printf "\n"
    printf "Memory: %s/%s MQb\n" "$_used_memory" "$_total_memory"
    printf "\n"
}

ui_process_killed() {
    local pid="$1"
    local process_memory="$2"
    printf "Process $pid killed. \n%d MQb released.\n" "$process_memory"
}

ui_print_memory() {
    local total="$1"
    local used="$2"
    local -i free=total-used
    printf "\n"
    printf "${UI_HEADER}"
    printf '%-10s %12s %12s %12s\n' "" "TOTAL" "USED" "FREE"
    printf "${RESET}"
    printf '%-10s %9dMQb %9dMQb %9dMQb\n' "Mem:" "$total" "$used" "$free"
    printf "\n"
}

ui_print_storage() {
    declare -n status="$1"
    declare -n content="$2"
    printf "\n"
    printf "${UI_HEADER}"
    printf "%-6s %-12s %s\n" "BLOCK" "STATUS" "CONTENT"
    printf "${RESET}"
    for block_id in $(printf '%s\n' "${!status[@]}" | sort -n); do
        local status_color
        case "${status[$block_id]}" in
            HEALTHY) status_color=$GREEN ;;
            CORRUPTED) status_color=$RED ;;
            PROTECTED) status_color=$BLUE ;;
            *) status_color= ;;
        esac
        printf "%-6s %s%-12s%s %s\n" \
            "$block_id" \
            "${status_color}" \
            "${status[$block_id]}" \
            "${RESET}" \
            "${content[$block_id]}"
        sleep "0.$((RANDOM % 3 + 1))"
    done
    printf "\n"
}

ui_print_system_log_storage_block_not_available() {
    local block_id="$1"
    printf "\n"
    printf "${RED}ERROR:${RESET} System Log Storage Block %s is corrupted.\n" "$block_id"
    printf "Ensure the block is healthy to access system logs.\n"
    printf "\n"
}

ui_print_recovery_not_available() {
    printf "\n"
    printf "${RED}ERROR:${RESET} Recovery service unavailable.\n"
    printf "Start the recovery service to access storage diagnostics.\n"
    printf "\n"
}

ui_print_archive_not_available() {
    printf "\n"
    printf "${RED}ERROR:${RESET} Archive service unavailable.\n"
    printf "Start the archive service to access archived data.\n"
    printf "\n"
}

ui_print_block_is_corrupted() {
    local block_id="$1"
    printf "${RED}ERROR:${RESET} Block %s is corrupted.\n" "$block_id"
}

ui_print_block_is_protected() {
    local block_id="$1"
    printf "${RED}ERROR:${RESET} Protected storage block %s.\n" "$block_id"
    printf "Access through archive service only.\n"
}

ui_print_loading_bar() {
    local loading_label="$1"
    local delay="$2"
    local i
    printf "%s" "$loading_label"
    for ((i = 0; i < 16; i++)); do
        sleep "$delay"
        printf "."
    done
    printf "\n\n"
}

ui_print_logs_summary() {
    awk '{print $2, $3}' | sort | uniq -c | sort -nr |
        awk -v yellow="$YELLOW" -v red="$RED" -v reset="$RESET" '
            {
                color = ($2 == "WARN") ? yellow : ($2 == "ERROR") ? red : ""
                printf "%-8s %s%-12s%s %s\n", $1, color, $2, reset, $3
            }'
}

ui_print_archive_status () {
    printf "\n"
    if [[ "$1" == "0" ]]; then
        printf "Archive is [${GREEN}UNLOCKED${RESET}].\n"
    else
        printf "Archive is [${RED}LOCKED${RESET}].\n"
    fi
    printf "\n"
}

ui_print_archive_unlocked() {
    printf "\n"
    ui_print_loading_bar "Unlocking & mounting archive" "0.5"
    printf "[ ${GREEN}OK${RESET} ] Authentication verified\n"
    sleep 1
    printf "[ ${GREEN}OK${RESET} ] Archive index loaded\n"
    sleep 1
    printf "[ ${GREEN}OK${RESET} ] Archive mounted\n"
    printf "\n"
    printf "${UI_HEADER}"
    printf "RECOVERY COMPLETE$\n"
    printf "\n"
    printf "All recoverable storage blocks are operational.\n"
    printf "Crew and mission records are now accessible.\n"
    printf "\n"
    printf "Use 'ls' to explore recovered documents.\n"
    printf "${RESET}"
    printf "\n"
}