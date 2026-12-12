ARCHIVE_DIR="$ROOT_DIR/filesystem/archive"

declare archive_unlocked=false

archive_is_unlocked() {
    if [[ "$archive_unlocked" != true ]]; then
        return 1
    fi
    return 0
}

archive_unlock() {
    if [[ -z "$1" ]]; then
        return 1
    fi
    local key="$1"
    if [[ "$key" != "4812" ]]; then
        return 2
    fi
    ui_print_archive_unlocked
    archive_unlocked=true
    return 0
}

archive_lock() {
    if [[ "$archive_unlocked" != true ]]; then
        return 1
    fi
    archive_unlocked=false
    return 0
}

archive_ls() {
    if [[ "$archive_unlocked" != true ]]; then
        return 1
    fi
    if [[ -n "$1" ]]; then
        ls -al "$ARCHIVE_DIR/$1"
    else
        ls -al "$ARCHIVE_DIR"
    fi
    return 0
}

archive_cat() {
    if [[ "$archive_unlocked" != true ]]; then
        return 1
    fi
    if [[ -z "$1" ]]; then
        return 2
    fi
    printf "\n"
    cat "$ARCHIVE_DIR/$1"
    printf "\n"
    return 0
}