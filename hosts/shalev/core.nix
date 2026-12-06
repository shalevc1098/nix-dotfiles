# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  inputs,
  pkgs,
  username,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Use the grub boot loader.
  boot.loader = {
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      efiInstallAsRemovable = true;
      useOSProber = true;
      default = "saved";
      configurationLimit = 5;

      splashImage = ./grub_wallpaper.jpg;

      # extraConfig = ''
      #   terminal_output console
      # '';
    };
  };

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  networking.hosts = {
    "192.168.1.193" = [ "shalevnas" ];
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  security.rtkit.enable = true;

  # Enable i2c
  hardware.i2c.enable = true;

  boot.tmp.useTmpfs = true;
  systemd.services.nix-daemon.environment.TMPDIR = "/var/tmp";

  # JMicron JM20337 USB-to-SATA bridge: disable UAS, WP detect, LUN scan, limit sectors
  boot.extraModprobeConfig = ''
    options usb-storage quirks=152d:2338:uwsm,174c:55aa:u
  '';
  services.udev.extraRules = ''
    ATTRS{idVendor}=="152d", ATTRS{idProduct}=="2338", ENV{ID_ATA_SMART_ACCESS}="none"
  '';

  # Enable colord for color profile management
  services.colord.enable = true;

  # User account info
  services.accounts-daemon.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Jerusalem";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IL";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IL";
    LC_IDENTIFICATION = "en_IL";
    LC_MEASUREMENT = "en_IL";
    LC_MONETARY = "en_IL";
    LC_NAME = "en_IL";
    LC_NUMERIC = "en_IL";
    LC_PAPER = "en_IL";
    LC_TELEPHONE = "en_IL";
    LC_TIME = "en_IL";
  };

  # Configure keymap in X11
  services.xserver = {
    xkb = {
      layout = "us";
      variant = "";
    };
    excludePackages = [ pkgs.xterm ];
  };

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.shalev = {
    isNormalUser = true;
    description = "shalev";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "input"
      "i2c"
      "lp"
    ];
    openssh.authorizedKeys.keys = [
      (builtins.readFile (
        builtins.fetchurl {
          url = "https://github.com/shalevc1098.keys";
          sha256 = "sha256:0r6923gi0kkl6yqgj0dx730ngd7gn9w4iyqg1rbhy6180ag0di5l";
        }
      ))
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  security = {
    sudo = {
      extraRules = [
        {
          users = [ "shalev" ];
          commands = [
            {
              command = "ALL";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];
    };
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://cache.nixos-cuda.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
    download-buffer-size = 536870912;
  };

  sops.secrets."nix_access_tokens" = {
    owner = username;
    mode = "0400";
  };

  nix.extraOptions = ''
    !include ${config.sops.secrets."nix_access_tokens".path}
  '';

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [
      "pnpm-10.29.2"
    ];
  };

  documentation.nixos.enable = false;
  documentation.man.enable = false;
  documentation.info.enable = false;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim
    wget
    nix-ld
    inotify-tools
    home-manager
    sddm-astronaut
    nixfmt
    glib
    gh
    jq
    openssl
    net-tools
    zenity
    dualsensectl
    chntpw
    (ffmpeg.override {
      withSamba = true;
    })
    lsof
    portaudio
    zip
    unzip
    ncdu
    chromaprint
  ];

  services.power-profiles-daemon.enable = true;

  powerManagement.cpuFreqGovernor = "performance";

  # services.desktopManager.plasma6.enable = true;
  services.displayManager.sddm = {
    enable = false;
    package = pkgs.kdePackages.sddm;
    extraPackages = with pkgs; [
      sddm-astronaut
    ];
    settings = {
      Theme = {
        Current = "sddm-astronaut-theme";
        CursorTheme = "breeze";
      };
    };
    # wayland = {
    #     enable = true;
    # };
  };

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 9666 9898 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
