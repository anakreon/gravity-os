declare -A process_names=(
    [101]="kernel"
    [102]="telemetry"
    [103]="backup"
    [104]="recovery"
    [105]="monitoring"
    [106]="archive"
)

declare -A process_memory=(
    [101]=128
    [102]=256
    [103]=512
    [104]=256
    [105]=128
    [106]=256
)

declare -A process_status=(
    [101]="RUNNING"
    [102]="RUNNING"
    [103]="UNRESPONSIVE"
    [104]="STOPPED"
    [105]="RUNNING"
    [106]="STOPPED"
)

declare total_memory=1024

processes_get_used_memory() {
    declare -i used_memory=0
    for pid in "${!process_memory[@]}"; do
        # if process is RUNNING or UNRESPONSIVE
        if [[ "${process_status[$pid]}" == "RUNNING" || "${process_status[$pid]}" == "UNRESPONSIVE" ]]; then
            used_memory+=${process_memory[$pid]}
        fi
    done
    printf '%d' "$used_memory"
}

process_get_process_memory() {
    local pid="$1"
    if [[ -z "${process_memory[$pid]}" ]]; then
        return 1
    fi
    printf '%d' "${process_memory[$pid]}"
}

processes_list() {
    ui_print_processes process_names process_memory process_status total_memory $(processes_get_used_memory)
}

processes_stop_process() {
    local pid="$1"
    if [[ -z "${process_status[$pid]}" ]]; then
        return 1
    fi
    if [[ "${process_status[$pid]}" == "STOPPED" ]]; then
        return 2
    fi
    # if process is the kernel, it cannot be stopped
    if [[ "$pid" -eq 101 ]]; then
        return 3
    fi
    if [[ "$pid" -eq 106 ]]; then
        archive_lock
    fi
    if [[ -n "${process_names[$pid]}" ]]; then
        process_status["$pid"]="STOPPED"
    fi
    return 0
}

processes_start_process() {
    local pid="$1"
    if [[ -z "${process_status[$pid]}" ]]; then
        return 1
    fi
    if [[ "${process_status[$pid]}" == "RUNNING" ]]; then
        return 2
    fi
    # if process is the kernel, it cannot be started
    if [[ "$pid" -eq 101 ]]; then
        return 3
    fi
    # if there is not enough memory to start the process, return 4
    if (( $(processes_get_used_memory) + process_memory[$pid] > total_memory )); then
        return 4
    fi
    # if process is the archive, it's data block must be healthy before starting
    if [[ "$pid" -eq 106 ]] && ! storage_is_block_healthy "04"; then
        return 5
    fi
    if [[ -n "${process_names[$pid]}" ]]; then
        process_status["$pid"]="RUNNING"
    fi
    return 0
}

processes_is_recovery_running() {
    processes_is_process_running 104
}

processes_is_archive_running() {
    processes_is_process_running 106
}

processes_is_process_running() {
    local pid="$1"
    if [[ -z "${process_status[$pid]}" ]]; then
        return 1
    fi
    if [[ "${process_status[$pid]}" == "RUNNING" ]]; then
        return 0
    else
        return 1
    fi
}