#!/usr/bin/env bash
set -o errexit
set -o pipefail

# Global cleanup status
FAILED=0

# --------------------------------------
#  VirtualBox Data Cleaner
# --------------------------------------
vboxdatacleaner() 
{
    echo "======================================"
    echo "       VBOXCLEANER - WARNING"
    echo "======================================"
    echo
    echo "This will permanently delete VirtualBox"
    echo "configuration and virtual machine data!"
    echo

    if [[ -z "${HOME:-}" || "$HOME" == "/" ]]; 
    then
        echo "Error: Invalid HOME directory."
        return 1
    fi

    # Check for running virtual machines
    if command -v VBoxManage >/dev/null 2>&1; 
    then
        # Define `runningvms`
        local runningvms
        runningvms=$(VBoxManage list runningvms)
        if [[ -n "$runningvms" ]]; 
        then
            echo "Error: Running VirtualBox machines detected!"
            echo "$runningvms"
            echo "Please shut down all VMs before continuing."
            return 1
        fi
    fi

    printf "Are you sure you want to continue? [y/N]: "
    read -r confirm

    if [[ "$confirm" != "y" ]]; 
    then
        echo "Aborted."
        return 1
    fi

    echo
    echo "Starting VirtualBox cleanup..."
    echo

    local targets=(
        "$HOME/.config/VirtualBox"
        "$HOME/VirtualBox"
        "$HOME/VirtualBox VMs"
    )

    # Define `target`
    local target
    for target in "${targets[@]}"; 
    do
        if [[ -e "$target" || -L "$target" ]];
        then
            echo "Removing: $target"
            if ! rm -rf -- "$target"; 
            then
                echo "Error: Failed to remove $target"
                return 1
            fi
        else
            echo "Skipping (not found): $target"
        fi
    done

    echo
    echo "VirtualBox cleanup completed successfully!"
}

# --------------------------------------
# Main execution
# --------------------------------------
vboxcleaner()
{
    echo
    echo "Starting Vbox cleanup..."
    vboxdatacleaner

    echo "Exiting in 2 seconds..."
    sleep 2

    return "$FAILED"
}

# --------------------------------------
# Main entry point
# --------------------------------------
main()
{
    vboxcleaner
}

main "$@"
