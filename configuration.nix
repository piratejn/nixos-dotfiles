{ config, lib, pkgs, inputs, ... }:
let
  unstable = import inputs.nixpkgs-unstable { 
     system = pkgs.system;
     config.allowUnfree = true;
  };

  # UNCOMMENT IF USING AMD GPU
  #pkgs-mesa = import inputs.nixpkgs-mesa { inherit (pkgs.stdenv.hostPlatform) system; };
in
{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # chaotic.scx.enable = true;
  # chaotic.scx.scheduler = "scx_lavd";

#  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  # boot.loader.grub = { # noooooooo grub moment
  #   enable = true;
  #   efiSupport = true;
  #   device = "nodev";
  #   useOSProber = true;
  # };
  boot.loader.grub.enable =false;


  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.timeout = 0; # if menu is needed, hold space during boot.

  networking.hostName = "nixos"; # Define your hostname.
  networking.networkmanager.enable = true;
  networking.wireguard.enable = true;
  netowkring.firewall.enable = true;
  services.resolved.enable = true;
  services.tailscale.enable = true;
  services.mullvad-vpn.enable = true;
  services.mullvad-vpn.package = pkgs.mullvad-vpn;

  time.timeZone = "America/Chicago";

  # Enable the X11 windowing system.
  # services.xserver = {
  #   enable = true;
  #   autoRepeatDelay = 200;
  #   autoRepeatInterval = 35;
  #   windowManager.niri.enable = true;  
  # };
  services.desktopManager.plasma6.enable = true;
  programs.niri.enable = true;
  services.displayManager.ly.enable = true;

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    KWIN_DRM_NO_AMS = "1";
  };

  # UNCOMMENT IF USING A NVIDIA GPU
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics = {
    enable= true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    modesetting.enable = true;
    open = false; # SET TO TRUE IF USING RTX20XX OR NEWER NVIDIA GPU
    nvidiaSettings = true;
    package = config.boot.kernelPackage.nvidiaPackages.stable; # Alternatively use .beta or .latest

    # Maybe try this:
    #package = config.boot.kernelPackage.nvidiaPackages.legacy_535;

    powerManagement.enable = false; # Set to true if seeing corruption when waking from sleep.
    powermanagement.fingrained = false;

    nvidiaPersistenced = true;

    #Uncomment if you have a laptop with Intel/Nvidia (Optimus) graphics.
    # Get bus IDs from `lspci | grep -E "VGA|3D"`.
#     prime = {
#       sync.enable = true;
#       intelBusId = "PCI:0:2:0";
#       nvidiaBusId = "PCI:1:0:0"
#     };
  }

  # Enable sound.
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;
  
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.udisks2.enable = true;


# UNCOMMENT THIS IF YOU HAVE AN AMD GPU!
#  hardware.graphics = {
#    enable = true;
#    enable32Bit = true;
#    package = pkgs-mesa.mesa.drivers;
#    package32 = pkgs-mesa.pkgsi686Linux.mesa.drivers;
#  };

  # Enable touchpad support (enabled default in most desktopManager).
  #services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘password = ’.
  users.users.jackson = {
   isNormalUser = true;
   uid=1000;
   extraGroups = [ "wheel" "networkmanager" "audio" "video" "input"]; # Enable ‘sudo’ for the user.
   packages = with pkgs; [
     tree
   ];
  };



  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];

    config =  {
        common.default = ["gtk"];
    };
  };

  nixpkgs.config.allowUnfree = true;

  programs.steam = {
    enable=true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    fzf
    ripgrep
    alacritty
    niri # needed for niri.
    xwayland-satellite # needed for niri.
    swaybg # background
    rofi # launcher
    inputs.noctalia.packages.${pkgs.system}.default
    quickshell
    (discord.override {
        withVencord = true;
    })
    spotify
    mullvad-vpn
    qownnotes
    neovim
    luaPackages.tree-sitter-cli
    obsidian
    gcc
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Tidy the Nix store:
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than-14d"'
  };
  nix.optimize.automatic = true;

  system.stateVersion = "26.05";
}
