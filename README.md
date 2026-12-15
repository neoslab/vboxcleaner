# Vboxcleaner - Powerful VirtualBox Data Cleaner

![Bash Version](https://img.shields.io/badge/bash-4.0%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)

Powerful and **destructive** Bash script that **removes VirtualBox configuration files and virtual machine data** from your user's home directory.

Vboxcleaner is designed to give you a clean VirtualBox environment by deleting local VirtualBox configurations and virtual machine directories. It's useful when troubleshooting, starting fresh, or reclaiming disk space.

> **WARNING:** This script permanently deletes your VirtualBox configuration and virtual machine data. All affected virtual machines, virtual hard disks, snapshots, and associated files will be lost. Use with extreme caution.

* * *

## Features

* Checks for running VirtualBox virtual machines before cleanup (when `VBoxManage` is available).
* Stops cleanup if running virtual machines are detected.
* Removes VirtualBox configuration files.
* Deletes VirtualBox machine directories.
* Deletes VirtualBox VM storage directories.
* Validates the user's home directory before deletion.
* Skips directories that do not exist.
* Reports cleanup errors.
* Includes an interactive confirmation prompt to prevent accidental execution.

* * *

## Usage

1. Clone or download this repository:

```bash
git clone https://github.com/neoslab/vboxcleaner.git
cd vboxcleaner
```

2. Make the script executable:

```bash
chmod +x vboxcleaner.sh
```

3. Run the script:

```bash
./vboxcleaner.sh
```

4. Confirm when prompted:

```text
======================================
       VBOXCLEANER - WARNING
======================================

This will permanently delete VirtualBox
configuration and virtual machine data!

Are you sure you want to continue? (y/N): y
```

Only lowercase `y` will authorize the cleanup.

* * *

## Requirements

* Bash 4.0 or newer.
* VirtualBox installed (recommended).
* `VBoxManage` available in PATH for running VM detection.
* Linux/macOS or a compatible Bash environment.
* Appropriate permissions to delete the targeted directories.

* * *

## Safety Mechanisms

The script includes several safety mechanisms to reduce the risk of accidental data loss.

### 1. Confirmation Prompt

Before performing any deletion, the script requests explicit confirmation:

```bash
read -r confirm

if [[ "$confirm" != "y" ]];
then
    echo "Aborted."
    return 1
fi
```

Only lowercase `y` allows the cleanup to proceed.

### 2. Running Virtual Machine Detection

When `VBoxManage` is available, the script checks whether any virtual machines are running:

```bash
runningvms=$(VBoxManage list runningvms)
if [[ -n "$runningvms" ]]; 
then
    echo "Error: Running VirtualBox machines detected!"
    return 1
fi
```

This prevents cleanup while VirtualBox reports active virtual machines.

### 3. Home Directory Validation

The script validates the `$HOME` environment variable before attempting to remove files:

```bash
if [[ -z "${HOME:-}" || "$HOME" == "/" ]];
then
    echo "Error: Invalid HOME directory."
    return 1
fi
```

* * *

## What Will Be Deleted?

| Resource | Location | Deleted? |
|---|---|---|
| VirtualBox Configuration | `~/.config/VirtualBox` | Yes |
| VirtualBox Machines | `~/VirtualBox` | Yes |
| VirtualBox VMs | `~/VirtualBox VMs` | Yes |
| Virtual Hard Disks | Inside targeted VM directories | Yes |
| VM Snapshots | Inside targeted VM directories | Yes |
| VirtualBox Application | System installation directory | No |
| Kernel Modules / Drivers | System directories | No |
| Other Users' VirtualBox Data | Other home directories | No |

**Note:** Only the listed directories are targeted. Other VirtualBox data stored elsewhere on your system will remain untouched.

* * *

## Disclaimer

This script is **destructive and irreversible**.

Once executed, all data contained in the targeted VirtualBox directories will be permanently deleted, including virtual machines, virtual hard disks, snapshots, and configuration files.

The script does not uninstall VirtualBox or remove system-wide drivers, kernel modules, or other users' data.

Make sure you have backups of any important virtual machines before proceeding.

Use only when you're absolutely sure you want to clean your VirtualBox environment.

* * *

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create a new branch (`git checkout -b feature/your-feature`).
3. Make your changes and commit them (`git commit -m "Add your feature"`).
4. Push to your branch (`git push origin feature/your-feature`).
5. Open a pull request with a clear description of your changes.

Ensure your code follows standard Bash scripting practices and includes appropriate tests.

* * *

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

* * *

## Contact

For any issues, suggestions, or questions regarding the project, please open a new issue on the official GitHub repository or reach out through the [GitHub Issues](issues) page for further assistance and follow-up.