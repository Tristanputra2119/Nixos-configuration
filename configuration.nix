# NixOS configuration
{ config, pkgs, ... }:

let
  # Nerd Fonts (JetBrainsMono + FiraCode) via override — aman di berbagai versi nixpkgs
  nerdFonts = pkgs.nerd-fonts.override { fonts = [ "JetBrainsMono" "FiraCode" ]; };

  # PHP kustom dengan ekstensi lengkap untuk LAMP
  myPhp = pkgs.php.buildEnv {
    extensions = { all, enabled }:
      with all; [
        # DB & driver
        mysqli pdo_mysql mysqlnd
        # Teks & i18n
        intl mbstring gettext iconv
        # File/gambar/XML
        exif gd xml xmlreader xmlwriter dom simplexml soap xsl zip
        # Jaringan & util
        curl sockets pcntl tokenizer session fileinfo filter
        # Crypto / math / lain
        sodium sqlite3 bcmath gmp
        # Performansi
        opcache
      ];
    extraConfig = ''
      date.timezone = "Asia/Makassar"
      memory_limit = 512M
      upload_max_filesize = 128M
      post_max_size = 128M
      max_execution_time = 120
      opcache.enable = 1
      opcache.memory_consumption = 128
      opcache.interned_strings_buffer = 16
      opcache.max_accelerated_files = 10000
    '';
  };
in
{
  imports = [ ./hardware-configuration.nix ];

  # Boot & kernel
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  
  
boot.loader.grub = {
  enable = true;
  efiSupport = true;
  device = "nodev";               # jangan tulis /dev/sda kalau pakai EFI
  useOSProber = true;             # biar GRUB deteksi Windows otomatis
};

  # Host & network
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Locale & time
  time.timeZone = "Asia/Makassar";
  i18n.defaultLocale = "en_US.UTF-8";

  # GNOME (pakai opsi baru)
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.xserver.xkb = { layout = "us"; variant = ""; };

  # Printing & audio
  services.printing.enable = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # User
  users.users.akira = {
    isNormalUser = true;
    description = "akira";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [ ];
  };

  # Unfree (untuk vscode)
  nixpkgs.config.allowUnfree = true;
  
# ===== FONTS (CJK + Emoji + Nerd) =====
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      dejavu_fonts
      liberation_ttf
      source-han-sans
      source-han-serif
      jetbrains-mono
      fira-code
    ];
    fontconfig = {
      enable = true;
      defaultFonts = {
     serif = [ "Noto Serif CJK JP" "Source Han Serif" "DejaVu Serif" ];
      sansSerif = [ "Noto Sans CJK JP" "Source Han Sans" "DejaVu Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" "FiraCode Nerd Font" "DejaVu Sans Mono" ];
      };
    };
  };

  
  # ===== LAMP =====
  services.httpd = {
    enable = true;
    adminAddr = "you@example.com";
    enablePHP = true;          # pengganti opsi lama phpSupport
    phpPackage = myPhp;
    virtualHosts = {
      "localhost" = {
        documentRoot = "/srv/http";
        extraConfig = ''
          DirectoryIndex index.php index.html
          <Directory "/srv/http">
            AllowOverride All
            Require all granted
          </Directory>
        '';
      };
    };
  };

  services.mysql = {
    enable = true;             # MariaDB
    package = pkgs.mariadb;
  };

  # Firewall web (opsional)
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  # ===== Paket sistem / CLI =====
  environment.systemPackages = with pkgs; [
    os-prober	
    myPhp
    openjdk17
    nodejs_24
    ruby
    python314
    git
    vim
    neovim
    wget
    curl
    gedit
    vscode              # VS Code (Microsoft, unfree)
    # vscodium          # Alternatif FOSS kalau mau
  ];

  system.stateVersion = "25.05";
}

