# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./happ-nixos/happ-module.nix
    ./common/nvidia.nix
    ./common/sddm.nix
    ./common/zram.nix
    ./common/wg0.nix
    ./common/qemu.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos-btw"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tomsk";

  home-manager.backupFileExtension = "backup";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  systemd.user.tmpfiles.rules = [
    "L+ /home/alice/.config/starship.toml - - - - ${./config/starship/starship.toml}"
  ];

  # Enable CUPS to print documents.
  services.printing.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };
  services.blueman.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nixpkgs.config.allowUnfree = true;

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  services.happ.enable = true;

  security.sudo.enable = false;
  programs.zsh.enable = true;

  security.doas.enable = true;
  security.doas.extraRules = [
    {
      users = ["joke"];
      keepEnv = true;
      persist = true;
    }
  ];

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  programs.fish.enable = true;

  users.users.joke = {
    isNormalUser = true;
    extraGroups = ["wheel" "audio" "users" "video" "vboxusers" "libvirtd" "kvm" "podman"];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMFJxZ2K21plISZimBYiJTqd74fv1WpVIdEnYZOtjk+S joke@nixos-btw"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAP9iobwD6AU3blJOmHboKnfPOD2ZlNQ+RyvueRiTa8l thinkpad x220"
    ];
  };

  programs.dconf.enable = true;

  programs.niri = {
    enable = true;
  };
  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
    config.common.default = "*";
  };

  virtualisation.virtualbox.host.enable = true;
  virtualisation.virtualbox.host.enableExtensionPack = true;

  security.polkit.enable = true;

  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    helix
    curl
    git
    ghostty
    yazi
    swaybg
    htop
    clang
    llvm
    waybar
    tmux
    cowsay
    feh
    fuzzel
    xwayland-satellite
    wineWow64Packages.stable
    winetricks
    cargo
    grc
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
    iosevka
    fantasque-sans-mono
    nerd-fonts.symbols-only
    nerd-fonts.jetbrains-mono
  ];

  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
      protonup-qt
    ];
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    ports = [3456];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  system.stateVersion = "26.05"; # Did you read the comment?
}
