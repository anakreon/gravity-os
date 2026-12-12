logs_read() {
    storage_read "02"
    return 0
}

logs_filter() {
    local keywords="$1"
    if [[ -z "$keywords" ]]; then
        return 1
    fi
    storage_read "02" | GREP_COLORS='mt=30;43' grep --color=always -Fi -- "$keywords"
    return 0
}

logs_summary() {
    storage_read "02" | ui_print_logs_summary
    return 0
}