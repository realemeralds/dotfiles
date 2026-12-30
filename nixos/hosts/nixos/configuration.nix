# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    inputs.home-manager.nixosModules.default
    inputs.sops-nix.nixosModules.sops

    # Basics
    ../../modules/nixos/boot.nix
    ../../modules/nixos/fonts.nix
    ../../modules/nixos/fwupd.nix
    ../../modules/nixos/gc.nix
    ../../modules/nixos/greeter.nix
    ../../modules/nixos/icons.nix
    ../../modules/nixos/libinput.nix
    ../../modules/nixos/python.nix
    ../../modules/nixos/rgb.nix
    ../../modules/nixos/ssh.nix
    ../../modules/nixos/sops.nix
    ../../modules/nixos/sound.nix
    ../../modules/nixos/tools.nix
    ../../modules/nixos/zsh.nix

    # Applications
    ../../modules/nixos/neofetch.nix
    ../../modules/nixos/itch.nix
    ../../modules/nixos/readest.nix
    ../../modules/nixos/restic.nix
    ../../modules/nixos/lutris.nix
    ../../modules/nixos/parsec.nix
    ../../modules/nixos/samba.nix
    ../../modules/nixos/spotify.nix
    ../../modules/nixos/steam.nix
    ../../modules/nixos/sunshine.nix
    ../../modules/nixos/syncthing.nix
    ../../modules/nixos/mcsr.nix
  ];

  networking.hostName = "nixos"; # Define your hostname.

  programs.nix-ld.enable = true;
  # programs.nix-ld.libraries = with pkgs; [
  #   # Add any missing dynamic libraries for unpackaged
  #   # programs here, NOT in environment.systemPackages
  # ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Singapore";
  time.hardwareClockInLocalTime = false; # https://wiki.nixos.org/wiki/Dual_Booting_NixOS_and_Windows

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_SG.UTF-8";
    LC_IDENTIFICATION = "en_SG.UTF-8";
    LC_MEASUREMENT = "en_SG.UTF-8";
    LC_MONETARY = "en_SG.UTF-8";
    LC_NAME = "en_SG.UTF-8";
    LC_NUMERIC = "en_SG.UTF-8";
    LC_PAPER = "en_SG.UTF-8";
    LC_TELEPHONE = "en_SG.UTF-8";
    LC_TIME = "en_SG.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.excludePackages = [ pkgs.xterm ];

  # Enable the Cinnamon Desktop Environment.
  services.desktopManager.cinnamon.enable = true;
  services.xserver.displayManager.lightdm.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true; # impure, use pw-jack if needed
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."filo" = {
    home = "/home/filo";
    isNormalUser = true;
    description = "Matt C.";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  home-manager = {
    useGlobalPkgs = true; # Use existing nixpkgs install (https://discourse.nixos.org/t/home-manager-does-not-allowunfree/25681/8)
    extraSpecialArgs = {
      inherit inputs; # also pass inputs to home-manager modules
      inherit (config.networking) hostName; # pass hostName for scripts.nix
    };
    users = {
      "filo" = import ./home.nix;
    };
    # https://github.com/nix-community/nixd/issues/705
    sharedModules = [
      inputs.nixcord.homeModules.nixcord
      inputs.zen-browser.homeModules.twilight
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
