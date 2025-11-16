# NixOS Configuration

This repository contains my personal NixOS configuration files. It's designed to set up a functional desktop environment with development tools and a LAMP stack.

## Features

*   **Desktop Environment:** GNOME with GDM display manager.
*   **Boot Loader:** GRUB with EFI support and `os-prober` enabled for potential dual-booting (e.g., with Windows).
*   **Networking:** Managed by NetworkManager.
*   **Time & Locale:** Timezone set to `Asia/Makassar` and default locale `en_US.UTF-8`.
*   **Audio:** Pipewire with ALSA and PulseAudio compatibility.
*   **Fonts:**
    *   Nerd Fonts (JetBrainsMono, FiraCode)
    *   Noto Fonts (CJK, Color Emoji)
    *   Source Han Sans/Serif
    *   DejaVu and Liberation fonts
    *   Custom font configuration for serif, sans-serif, and monospace.
*   **LAMP Stack:**
    *   Apache (httpd) web server.
    *   Custom PHP build with extensive extensions (MySQLi, PDO, Intl, MBString, GD, cURL, Sockets, Opcache, etc.) and optimized `php.ini` settings (e.g., `date.timezone = "Asia/Makassar"`, `memory_limit = 512M`).
    *   MariaDB (MySQL) database server.
    *   Firewall configured to allow HTTP (80) and HTTPS (443) traffic.
*   **Development Tools:**
    *   OpenJDK 17
    *   Node.js 24
    *   Ruby
    *   Python 3.14
    *   Git
    *   Vim & Neovim
    *   VS Code (unfree package enabled)
    *   `wget`, `curl`, `gedit`
*   **User Configuration:** A user named `akira` is created with `networkmanager` and `wheel` groups.

## File Structure

*   `configuration.nix`: The main NixOS configuration file, defining system-wide settings, services, packages, and user configurations.
*   `hardware-configuration.nix`: Automatically generated hardware-specific settings, including kernel modules, file systems, and network interface configurations. **Do not modify this file directly.**

## Usage

To apply this configuration to your NixOS system:

1.  Clone this repository to `/etc/nixos/` (or symlink it).
2.  Ensure your `hardware-configuration.nix` is correctly generated for your system.
3.  Rebuild your NixOS system:
    ```bash
    sudo nixos-rebuild switch
    ```

## Important Notes

*   **Unfree Packages:** This configuration enables `nixpkgs.config.allowUnfree = true;` to install proprietary software like VS Code.
*   **Dual Boot:** The `boot.loader.grub.useOSProber = true;` setting is enabled, which helps GRUB detect other operating systems (like Windows) during boot.
*   **PHP Customization:** The `myPhp` package is a custom build of PHP with specific extensions and `php.ini` settings tailored for web development.
*   **Hardware Configuration:** Remember that `hardware-configuration.nix` is machine-specific. If you use this configuration on a different machine, you will need to generate a new `hardware-configuration.nix` for that machine using `nixos-generate-config`.
