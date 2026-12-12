read_commands() {
    while true; do
        read -r -p "$(ui_get_shell)" -a input || break

        case "${input[0]}" in
            ps)     cmd_ps ;;
            kill)   cmd_kill "${input[1]}" ;;
            start)  cmd_start "${input[1]}" ;;
            free)   cmd_free ;;
            disk)   cmd_disk "${input[@]:1}" ;;
            logs)   cmd_logs "${input[@]:1}" ;;
            ls)     cmd_ls "${input[@]:1}" ;;
            cat)    cmd_cat "${input[@]:1}" ;;
            archive) cmd_archive "${input[@]:1}" ;;
            help)   cmd_help ;;
            clear)  clear ;;
            exit)   break ;;
            "")     ;;
            *)      echo "Command not found: ${input[0]}" ;;
        esac
    done
}

cmd_help() {
    ui_print_help
}

cmd_ps() {
    processes_list
}

cmd_kill() {
    if [[ -z "$1" ]]; then
        echo "Usage: kill <PID>"
        return
    fi
    local pid="$1"
    processes_stop_process "$pid"
    case $? in
        0) ui_process_killed "$pid" "$(process_get_process_memory "$pid")" ;;
        1) echo "No such process: $pid" ;;
        2) echo "Process $pid is already stopped" ;;
        3) echo "Kernel cannot kill process $pid" ;;
        *) echo "Failed to kill process $pid" ;;
    esac
}

cmd_start() {
    if [[ -z "$1" ]]; then
        echo "Usage: start <PID>"
        return
    fi
    local pid="$1"
    processes_start_process "$pid"
    case $? in
        0) echo "Process $pid started" ;;
        1) echo "No such process: $pid" ;;
        2) echo "Process $pid is already running" ;;
        3) echo "Kernel cannot start process $pid" ;;
        4) echo "Insufficient resources to start process $pid" ;;
        5) echo "Cannot start archive service: archive index corrupted." ;;
        *) echo "Failed to start process $pid" ;;
    esac
}

cmd_disk() {
    if [[ -z "$1" ]]; then
        echo "Usage: disk <scan|read|recover|help> [key]"
        return
    fi
    case "$1" in
        help) ui_print_storage_help ; return 0 ;;
    esac
    if ! processes_is_recovery_running; then
        ui_print_recovery_not_available
        return 1
    fi
    case "$1" in
        scan) storage_scan ;;
        read) storage_read "$2"
            case $? in
                1) echo "Usage: disk read <block_id>" ;;
                2) ui_print_block_is_corrupted "$2" ;;
                3) ui_print_block_is_protected "$2" ;;
                4) echo "Unknown storage block: $2" ;;
            esac
        ;;
        recover) storage_recover "$2" "$3"
            case $? in
                0) echo "Storage block $2 recovered successfully" ;;
                1) echo "Usage: disk recover <block_id> <recovery_key>" ;;
                2) echo "Block $2 is not corrupted" ;;
                3) echo "Recovery key for block $2 is incorrect" ;;
                4) echo "Unknown storage block: $2" ;;
            esac
             ;;
        *) echo "Unknown disk command" ;;
    esac
}

cmd_logs() {
    case "$1" in
        help) ui_print_logs_help ; return 0 ;;
    esac
    if ! storage_is_block_healthy "02"; then
        ui_print_system_log_storage_block_not_available "02"
        return 1
    fi
    # if run without arguments, show full logs
    if [[ -z "$1" ]]; then
        logs_read
        return 0
    fi
    # if run with a keyword, filter logs
    case "$1" in
        filter) logs_filter "$2"
            case $? in
                1) echo "Usage: logs filter <keyword>" ;;
            esac
         ;;
        summary) logs_summary ;;
        *) echo "Unknown logs command" ;;
    esac
}

cmd_archive() {
    if [[ -z "$1" ]]; then
        echo "Usage: archive <status|unlock|lock|help> [key]"
        return
    fi
    case "$1" in
        help) ui_print_archive_help ; return 0 ;;
    esac
    if ! processes_is_archive_running ; then
        ui_print_archive_not_available
        return 1
    fi
    case "$1" in
        unlock) archive_unlock "$2"
            case $? in
                0) echo "Archive unlocked successfully" ;;
                1) echo "Usage: archive unlock <key>" ;;
                2) echo "Failed to unlock archive with key $2" ;;
            esac
         ;;
        lock) archive_lock
            case $? in
                0) echo "Archive locked successfully" ;;
                1) echo "Archive is already locked" ;;
            esac
         ;;
        status) archive_is_unlocked; ui_print_archive_status "$?";;
        *) echo "Unknown archive command" ;;
    esac
}

cmd_free() {
    ui_print_memory "$total_memory" "$(processes_get_used_memory)"
}

cmd_ls() {
    if ! processes_is_archive_running; then
        ui_print_archive_not_available
        return 1
    fi
    if ! archive_is_unlocked; then
        ui_print_archive_status 1
        return 1
    fi
    archive_ls "$@"
    case $? in
        1) ui_print_archive_status 1 ;;
    esac
}

cmd_cat() {
    if ! processes_is_archive_running; then
        ui_print_archive_not_available
        return 1
    fi
    if ! archive_is_unlocked; then
        ui_print_archive_status 1
        return 1
    fi
    archive_cat "$@" 
     case $? in
        1) ui_print_archive_status 1 ;;
        2) echo "Usage: cat <file>" ;;
    esac
}
