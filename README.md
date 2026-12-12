# Gravity OS

Gravity OS is an interactive Bash-based simulation of a damaged spaceship's operating system, developed as a standalone companion to the [**Gravity Optional**](https://github.com/anakreon/gravity-optional/) text adventure.

## Objective

Following a critical system failure, the player must restore system services, manage available memory, recover corrupted storage blocks, investigate system logs and unlock a protected archive containing crew and mission records.

## Requirements

- Bash 4.3 or newer
- Standard GNU/Linux command-line utilities

## Usage

```bash
bash gravity-os.sh
```

Type `help` to display available commands.

## Commands

| Command | Description |
|---|---|
| `ps` | List system processes |
| `free` | Display memory usage |
| `kill <PID>` | Stop a process |
| `start <PID>` | Start a process |
| `disk help` | Storage diagnostics and recovery |
| `logs help` | System log analysis |
| `archive help` | Protected archive management |
| `ls [DIR]` | List archive contents |
| `cat <FILE>` | Read an archived file |
| `clear` | Clear the screen |
| `exit` | Exit the recovery shell |

## Implementation

The application uses Bash functions, associative arrays, conditional statements, loops, pipelines and standard system utilities. Its functionality is divided into separate modules for process management, storage, logs, archive access, command handling and terminal output.

Processes, memory and storage failures are simulated. No actual system processes are terminated.
