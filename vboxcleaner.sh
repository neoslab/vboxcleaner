#!/usr/bin/env bash
set -o errexit
set -o pipefail

# Global cleanup status
FAILED=0

# Global cleanup targets
TARGETS=()

# Track duplicate directories
declare -A SEEN_TARGETS=()

# --------------------------------------
# Validate HOME directory
# --------------------------------------
checkhome()
{
    if [[ -z "${HOME:-}" || "$HOME" == "/" || ! -d "$HOME" ]];
    then
        echo "Error: Invalid HOME directory."
        return 1
    fi

    return 0
}

# --------------------------------------
# Add cleanup target
# --------------------------------------
addtarget()
{
    local target="$1"

    # Ignore missing directories
    if [[ ! -e "$target" && ! -L "$target" ]];
    then
        return 0
    fi

    # Safety protection
    if [[ "$target" == "/" || "$target" == "$HOME" ]];
    then
        echo "Error: Unsafe cleanup target: $target"
        return 1
    fi

    # Avoid duplicate directories
    if [[ -z "${SEEN_TARGETS["$target"]+exists}" ]];
    then
        TARGETS+=("$target")
        SEEN_TARGETS["$target"]=1
    fi

    return 0
}

# --------------------------------------
# Discover VirtualBox directories
# --------------------------------------
discovertargets()
{
    # Define variables
    local vm_list
    local vm_line
    local uuid
    local info
    local cfgfile
    local target

    # Reset targets
    TARGETS=()
    SEEN_TARGETS=()

    # Add VirtualBox configuration
    addtarget "$HOME/.config/VirtualBox" || return 1

    # Add conventional VM directories
    addtarget "$HOME/VirtualBox" || return 1
    addtarget "$HOME/VirtualBox VMs" || return 1

    # Retrieve registered virtual machines
    if ! vm_list=$(VBoxManage list vms);
    then
        echo "Error: Unable to retrieve VirtualBox machines."
        return 1
    fi

    # Process registered virtual machines
    while IFS= read -r vm_line;
    do
        [[ -z "$vm_line" ]] && continue

        # Extract VM UUID
        uuid=$(sed -n 's/.*{\([^}]*\)}.*/\1/p' <<< "$vm_line")

        if [[ -z "$uuid" ]];
        then
            echo "Error: Unable to identify VM UUID."
            return 1
        fi

        # Retrieve VM information
        if ! info=$(VBoxManage showvminfo "$uuid" --machinereadable);
        then
            echo "Error: Unable to inspect VM: $uuid"
            return 1
        fi

        # Extract configuration file location
        cfgfile=$(sed -n 's/^CfgFile="\(.*\)"$/\1/p' <<< "$info")

        if [[ -z "$cfgfile" ]];
        then
            echo "Error: Unable to locate VM configuration: $uuid"
            return 1
        fi

        # Get actual VM directory
        target=$(dirname -- "$cfgfile")

        # Register discovered directory
        if ! addtarget "$target";
        then
            return 1
        fi

    done <<< "$vm_list"

    echo
    echo "VirtualBox directory discovery completed."
    echo "Discovered directories: ${#TARGETS[@]}"

    return 0
}

# --------------------------------------
# Check VirtualBox availability and VMs
# --------------------------------------
checkvbox()
{
    if ! command -v VBoxManage >/dev/null 2>&1;
    then
        echo "Error: VBoxManage is not installed or not in PATH."
        echo "Cannot safely discover custom VM directories."
        return 1
    fi

    # Check running virtual machines
    local runningvms

    if ! runningvms=$(VBoxManage list runningvms);
    then
        echo "Error: Unable to check running VirtualBox machines."
        return 1
    fi

    if [[ -n "$runningvms" ]];
    then
        echo "Error: Running VirtualBox machines detected!"
        echo
        echo "$runningvms"
        echo
        echo "Please shut down all VMs before continuing."
        return 1
    fi

    echo "VirtualBox check: No running VMs detected."

    # Discover cleanup targets
    if ! discovertargets;
    then
        return 1
    fi

    return 0
}

# --------------------------------------
# Display cleanup environment
# --------------------------------------
warnshow()
{
    echo
    echo "======================================"
    echo "       VBOXCLEANER - WARNING"
    echo "======================================"
    echo
    echo "User: ${USER:-unknown}"
    echo "HOME: $HOME"
    echo

    echo "This operation will permanently delete:"
    echo

    if ((${#TARGETS[@]}));
    then
        local target

        for target in "${TARGETS[@]}";
        do
            echo "  - $target"
        done
    else
        echo "  No VirtualBox directories found."
    fi

    echo
    echo "WARNING: This operation is irreversible!"
    echo
    echo "All virtual machines, virtual disks, snapshots"
    echo "and configuration data inside these directories"
    echo "will be permanently deleted."
    echo
}

# --------------------------------------
# Confirmation prompt
# --------------------------------------
cleanconfirm()
{
    # Define confirm
    local confirm

    read -r -p "Are you sure? [y/N]: " confirm

    if [[ "$confirm" != "y" ]];
    then
        echo "Aborted."
        return 1
    fi

    return 0
}

# --------------------------------------
# Cleanup helper
# --------------------------------------
cleanstep()
{
    # Define description
    local description="$1"
    shift

    echo "$description"
    if "$@";
    then
        echo "Done."
    else
        echo "Error: Cleanup step failed!"
        FAILED=1
    fi
}

# --------------------------------------
# Remove discovered directories
# --------------------------------------
removeall()
{
    # Define variables
    local target
    local result=0

    if ((${#TARGETS[@]} == 0));
    then
        echo "No VirtualBox directories to remove."
        return 0
    fi

    for target in "${TARGETS[@]}";
    do
        echo
        echo "Removing: $target"

        if rm -rf -- "$target";
        then
            echo "Removed successfully."
        else
            echo "Error: Failed to remove: $target"
            result=1
        fi
    done

    return "$result"
}

# --------------------------------------
# Final cleanup report
# --------------------------------------
reportshow()
{
    echo
    echo "=========================================="

    if ((FAILED == 0));
    then
        echo "VirtualBox cleanup completed successfully!"
    else
        echo "VirtualBox cleanup completed with errors."
        echo "Please inspect the output above."
    fi

    echo "=========================================="
    echo
}

# --------------------------------------
# Main execution
# --------------------------------------
vboxcleaner()
{
    if ! checkhome;
    then
        return 1
    fi

    if ! checkvbox;
    then
        return 1
    fi

    warnshow

    if ! cleanconfirm;
    then
        return 1
    fi

    echo
    echo "Starting VirtualBox cleanup..."
    cleanstep "Removing discovered VirtualBox directories..." removeall
    reportshow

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