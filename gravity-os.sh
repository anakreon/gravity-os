#!/bin/bash
#
# Author: Martin Hula
# Project: Gravity OS
#
# Description:
# Interactive simulation of a damaged spaceship's
# operating system. The user must restore system
# services, recover corrupted storage blocks and
# unlock the protected archive.
#
# Usage:
#   bash gravity-os.sh
#
# Type 'help' to display available commands.

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$ROOT_DIR/lib/archive.sh"
source "$ROOT_DIR/lib/command.sh"
source "$ROOT_DIR/lib/logs.sh"
source "$ROOT_DIR/lib/processes.sh"
source "$ROOT_DIR/lib/storage.sh"
source "$ROOT_DIR/lib/ui.sh"

main() {
    ui_print_intro
    read_commands
    ui_print_outro
}

main "$@"