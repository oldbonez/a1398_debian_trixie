# a1398_debian_trixie

## Purpose

Documentation, scripts, and operational notes for running **Debian 13 (Trixie)** on a **MacBook Pro Retina Mid-2015 (A1398)** with:

- ZFSBootMenu
- OpenZFS root filesystem
- XFCE desktop
- Homebrew-managed DevSecOps tooling
- Mac-specific tweaks and diagnostics
- **SUSPEND TO RAM ONLY!!!** It's a deliberate choice.
- Should you want full hybernation, create a separate LUKS swap partition, outside the zfs pool.

This repository acts as the single source of truth for rebuilding, troubleshooting, and maintaining the system.

## Directory Layout

### bootstrap/

Initial provisioning scripts used during system installation and post-install configuration.

Examples:

- Debian package installation
- Initial system updates
- Basic workstation preparation

### brew_tweakings/

Homebrew configuration for Debian.

Contains:

- Brewfile exports
- Homebrew installation notes
- DevSecOps package installation scripts

Notable tooling includes:

- Terraform
- Vault
- Consul
- Packer
- Helm
- kubectl
- k9s
- Checkov
- Syft
- Grype
- GitHub CLI
- GitLab CLI

### diag_scripts/

Hardware and operating-system diagnostics.

Examples:

- Disk inspection
- APFS discovery
- ZFS validation
- General MacBook platform diagnostics

### papers/

Long-form documentation and setup guides.

Contains:

- Main installation document
- Hardware notes
- Configuration decisions
- Lessons learned during deployment

### papers/shorts/

Topic-specific notes and operational runbooks.

Examples:

- Swap configuration
- keyd configuration
- Login screen customization

These notes may later be merged into the main documentation.

### zsh_deb/

Zsh customisation and shell environment configuration.

## Workflow

1. Install Debian Trixie.
2. Configure ZFSBootMenu and OpenZFS root.
3. Configure XFCE desktop.
4. Configure keyd keyboard mappings.
5. Configure swap and memory tuning.
6. Install Homebrew.
7. Apply DevSecOps Brewfile or package installation scripts.
8. Install workstation utilities:
   - flirc
   - dino
   - lightdm-gtk-greeter-settings
   - meld
9. Run diagnostic and validation scripts.
10. Document findings and improvements.

## Package Management Philosophy

Debian APT manages:

- Kernel
- Firmware
- Drivers
- ZFS
- System services
- Desktop environment

Homebrew manages:

- DevSecOps tooling
- Developer utilities
- Cross-platform command-line applications

This provides a consistent userland experience across macOS and Debian while keeping operating-system components under native Debian package management.

## Machine

### Hardware

- MacBook Pro Retina Mid-2015 (A1398)
- OWC Aura Pro X2 NVMe SSD

### Software

- Debian 13 (Trixie)
- XFCE
- ZFSBootMenu
- OpenZFS root filesystem
- Homebrew

