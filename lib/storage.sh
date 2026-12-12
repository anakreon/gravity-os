declare -A storage_block_status=(
    [01]="HEALTHY"
    [02]="CORRUPTED"
    [03]="HEALTHY"
    [04]="CORRUPTED"
    [05]="PROTECTED"
)

declare -A storage_block_content=(
    [01]="System configuration"
    [02]="System logs"
    [03]="Recovery metadata"
    [04]="Archive index"
    [05]="Archive data"
)

declare -A storage_block_file=(
    [01]="configuration.txt"
    [02]="system.log"
    [03]="recovery.txt"
    [04]="archive-index.txt"
    [05]="archive-data.txt"
)

declare -A storage_recovery_key=(
    [01]=""
    [02]="A71F"
    [03]=""
    [04]="C82D"
    [05]=""
)

storage_scan() {
    ui_print_storage storage_block_status storage_block_content
}

storage_is_block_healthy() {
    local block_id="$1"
    [[ "${storage_block_status[$block_id]}" == "HEALTHY" ]]
}

storage_read() {
    local block_id="$1"
    if [[ -z "$block_id" ]]; then
        return 1
    fi
    # if block ID is invalid, return 4
    if [[ -z "${storage_block_status[$block_id]}" ]]; then
        return 4
    fi
    # if is corrupted, return 2
    if [[ "${storage_block_status[$block_id]}" == "CORRUPTED" ]]; then
        return 2
    fi
    # if is protected, return 3
    if [[ "${storage_block_status[$block_id]}" == "PROTECTED" ]]; then
        return 3
    fi
    cat "${ROOT_DIR}/filesystem/${storage_block_file[$block_id]}"
    return 0
}

storage_recover() {
    local block_id="$1"
    local recovery_key="$2"
    if [[ -z "$block_id" || -z "$recovery_key" ]]; then
        return 1
    fi
    # if block ID is invalid, return 4
    if [[ -z "${storage_block_status[$block_id]}" ]]; then
        return 4
    fi
    # if not corrupted, return 2
    if [[ "${storage_block_status[$block_id]}" != "CORRUPTED" ]]; then
        return 2
    fi
    # if recovery key is incorrect, return 3
    if [[ "${storage_recovery_key[$block_id]}" != "$recovery_key" ]]; then
        return 3
    fi
    ui_print_loading_bar "Recovering storage block $block_id" "0.25"
    storage_block_status["$block_id"]="HEALTHY"
    return 0
}