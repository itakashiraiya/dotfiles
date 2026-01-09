# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  lib,
  pkgs,
  ...
}: let
  myOverlay = self: super: {
    # override x-terminal-emulator to launch kitty
    x-terminal-emulator = super.writeShellScriptBin "x-terminal-emulator" ''
      #!/usr/bin/env bash
      exec kitty "$@"
    '';
  };
in {
  nixpkgs.overlays = [myOverlay];

  services.udev.extraRules = ''
    SUBSYSTEM=="leds", KERNEL=="<kbd_led>", MODE="0660"
  '';

  # security.sudo.configFile = "/etc/nixos/sudoers-kbdLight";

  # security.sudo.extraRules = [
  #   "viktor ALL=(ALL) NOPASSWD: /home/viktor/dev/bin/kbdLight"
  # ];

  # time.timeZone = "Europe/Stockholm";
  time.timeZone = "Europe/Lisbon";

  services.timesyncd.enable = true;

  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./dev/default.nix
  ];

  nix = {
    gc.automatic = true;
    # gc.dates = "weekly";
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = false;
  # boot.uki.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    useOSProber = true;
    device = "nodev";
    efiSupport = true;
    splashImage = null;
    font = null;
    theme = null;
    copyKernels = false;
    configurationLimit = 3;
    # enableCryptodisk = true;
  };

  boot.plymouth.enable = false;

  # networking.hostName = "nixos"; # Define your hostname.
  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.

  # Set your time zone.
  # time.timeZone = "Europe/Amsterdam";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  console = {
    # font = "Lat2-Terminus16";
    # keyMap = "gb";
    useXkbConfig = true; # use xkb.options in tty.
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  # services.xserver.windowManager.i3.enable = true;
  services.xserver.displayManager = {
    startx.enable = true;
    gdm.enable = false;
    lightdm.enable = false;
  };
  services.displayManager = {
    sddm.enable = false;
  };

  # Configure keymap in X11
  services.xserver.xkb.layout = "gb";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # services.plymouth.enable = false;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.viktor = {
    isNormalUser = true;
    extraGroups = ["wheel" "video" "audio" "input"]; # Enable ‘sudo’ for the user.
    #   packages = with pkgs; [
    #     tree
    #   ];
  };

  # services.firefoxpwa.enable = true;

  programs.firefox = {
    enable = true;

    #    profiles.default.extensions = [
    #      (builtins.fetchFromGitHub {
    #        owner = "filips123";
    #        repo = "PWAsForFirefox";
    #        # rev = "v1.0.1"; # or a pinned commit hash
    # rev = "c508e96";
    #        sha256 = "sha256-0ajqv5fcgkq1xwdindrlc4prsr1wa8znmaw4c1i6vxr6h094hllb";
    #      })
    #    ];
    # webapps.discord = {
    #   url = "https://discord.com/app";
    #   id = 1;
    #
    #   # extraSettings = config.programs.firefox.profiles."vikto".settings;
    #   backgroundColor = "#202225";
    #
    #   comment = "All-in-one voice and text chat for gamers that's free, secure, and works on both your desktop and phone.";
    #   genericName = "Internet Messenger";
    #   categories = ["Network" "InstantMessaging"];
    # };
  };

  hardware.graphics.enable = true;
  # hardware.opengl.driSupport = true;
  hardware.graphics.enable32Bit = true;

  # export LD_LIBRARY_PATH=${pkgs.libGL}/lib/;
  environment.variables = {
    LD_LIBRARY_PATH = "asalamaleko";
    WOW = "wiw";
  };

  environment.systemPackages = with pkgs; [
    alacritty
    rofi
    picom
    feh
    xclip
    mesa
    libGL
    flameshot
    gcc
    i3
    i3status
  ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # Did you read the comment?
}
