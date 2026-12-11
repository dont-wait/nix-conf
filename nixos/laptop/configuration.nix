{
  lib,
  config,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./custom.nix
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    kernelParams = [
      "i915.enable_fbc=0"
    ];

  };

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager = {
    enable = true;
  };
  # Set your time zone.
  time.timeZone = "Asia/Ho_Chi_Minh";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons = with pkgs; [
      fcitx5-gtk
      #fcitx5-configtool
      qt6Packages.fcitx5-unikey
    ];
  };

  # Force the environment variables globally
  environment.sessionVariables = {
    GTK_IM_MODULE = lib.mkForce "fcitx";
    QT_IM_MODULE = lib.mkForce "fcitx";
    XMODIFIERS = "@im=fcitx";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
  };

  # Add this if you use Brave or Google Chrome
  programs.chromium.extraOpts = {
    enable = true;
    extraArgs = [
      "--gtk-version=4"
      "--disable-features=WaylandFractionalScaleV1"
      "--enable-features=UseOzonePlatform"
      "--ozone-platform=wayland"
    ];
  };

  # Config
  services.xserver = {
    enable = true;
    # displayManager.lightdm.enable = true;
    # windowManager.i3.enable = true;

    xkb = {
      layout = "us";
      variant = "";
      options = "caps:escape";
    };
    dpi = 96; # 96 (100%), 120 (125%), 144 (150%), 192 (200%)
    deviceSection = ''
      Option "TearFree" "true"
    '';

  };

  programs.sway = {
    enable = true;
    xwayland.enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
  };

  programs.niri.enable = true;

  # Hyprland session for testing lookapp blur (kunkka19xx/look#734).
  programs.hyprland.enable = true;

  # Let niri-session inherit the complete user PATH from Home Manager.
  systemd.user.services.niri.enableDefaultPath = false;

  services.libinput.touchpad.naturalScrolling = true;

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
    ];
    wlr.settings.screencast = {
      chooser_type = "simple";
      chooser_cmd = "${pkgs.slurp}/bin/slurp -f 'Monitor: %o' -or";
    };
    config = {
      common.default = [ "gtk" ];
      sway.default = lib.mkForce [
        "wlr"
        "gtk"
      ];
      # niri."org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
    };
    xdgOpenUsePortal = true;
  };

  # services.displayManager.defaultSession = "niri";
  # services.displayManager.defaultSession = "none+i3";
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        # Sway remains the fallback/default; press F3 in tuigreet to choose Niri.
        # --background matrix starts the matrix rain right away (F4 still opens
        # the animation switcher).
        # Use NixOS desktop entries: Niri's Exec is niri-session, not bare niri.
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --background matrix --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --cmd sway";
        user = "greeter";
      };
    };
  };
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [ intel-media-driver ];
  };
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  security.polkit.enable = true;
  security.pam.services.swaylock = { };

  # Enable Flatpak
  services.flatpak.enable = true;

  # File GUI
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.udev.extraRules = ''
    # Raspberry Pi Pico Bootloader (RPI-RP2)
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="2e8a", ATTRS{idProduct}=="0003", MODE="0666", TAG+="uaccess"
    # Raspberry Pi Pico CDC-UART Serial
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="2e8a", ATTRS{idProduct}=="000a", MODE="0666", TAG+="uaccess", GROUP="dialout"
  '';
  services.tumbler.enable = true;
  programs.dconf.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;

  };

  # for global user
  users.defaultUserShell = pkgs.zsh;

  users.users.dontwait.shell = pkgs.zsh;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.dontwait = {
    isNormalUser = true;
    description = "dontwait";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "adbusers"
      "plugdev"
      "storage"
      "disk"
      "video"
      "render"
      "kvm"
      "libvirtd"
      "input"
      "dialout"
    ];
    packages = with pkgs; [
      #  thunderbird
      docker
    ];

  };

  # Install firefox.
  programs.firefox.enable = true;

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
  ];
  programs.bash.completion.enable = true;

  programs.nm-applet.enable = true;

  nixpkgs.config = {
    allowBroken = true;
    allowUnfree = true;
    android_sdk.accept_license = true;
  };

  programs.lookapp.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    gh
    curl
    unzip
    zip
    gnutar
    gzip
    home-manager
    stdenv.cc.cc
    zlib
    glib
    gcc
    cmake
    fontconfig
    freetype
    libGL
    tree
    pulseaudio
    vulkan-loader
    intel-compute-runtime
    openvpn
    i3status
    networkmanager-openvpn
    update-systemd-resolved
    fuse
    appimage-run
    wshowkeys
  ];

  security.wrappers.wshowkeys = {
    source = "${pkgs.wshowkeys}/bin/wshowkeys";
    owner = "root";
    group = "root";
    setuid = true;
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  virtualisation.docker.enable = true;
  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [
    443
    80
    22
  ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = true;

  # KVM/QEMU via libvirt
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  # Garbage Collector Setting
  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  nix.gc.options = "--delete-older-than 7d";

  system.autoUpgrade = {
    enable = false;
    flake = "/home/dontwait/nix#laptop"; # Path to your flake and the output name
    flags = [
      "--update-input"
      "nixpkgs"
      "--commit-lock-file" # Automatically commits the flake.lock change to your git repo
    ];
    dates = "weekly"; # Can be "daily", "04:00", etc.
    randomizedDelaySec = "45min";
  };

  system.stateVersion = "26.05";

}
