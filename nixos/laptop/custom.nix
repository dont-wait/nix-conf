{
  pkgs,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.substituters = [ "https://ghostty.cachix.org" ];
  nix.settings.trusted-public-keys = [
    "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
  ];

  # Shell Envs
  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  environment.systemPackages = with pkgs; [
    docker-compose
    lazydocker
    hurl
    lazygit
    tlrc
    gnumake
    (discord.override {
      commandLineArgs = "--enable-features=VaapiVideoEncoder,VaapiVideoDecoder,UseOzonePlatform --ozone-platform=wayland";
    })
    fastfetch
    tree
    btop
    ffmpeg # video, graphics
    vlc
    xclip # clipboard
    unzip
    brightnessctl
    cargo-tauri
    spotify-spotx
    (pkgs.callPackage ../../pkgs/showmethekey.nix { }) # on-screen keys, keycast style

    inputs.nixgl.packages.${pkgs.stdenv.hostPlatform.system}.nixGLIntel

    gcc-arm-embedded
    picotool
  ];

  nixpkgs = {
    config.allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "spotify"
        "spotify-spotx"
        "discord"
      ];
    overlays = [ inputs.spotx-nix.overlays.default ];
  };

  boot.loader.systemd-boot.configurationLimit = 5;
  systemd = {
    targets = {
      sleep = {
        enable = true;
        unitConfig.DefaultDependencies = "no";
      };
      suspend = {
        enable = true;
        unitConfig.DefaultDependencies = "no";
      };
      hibernate = {
        enable = true;
        unitConfig.DefaultDependencies = "no";
      };
      "hybrid-sleep" = {
        enable = false;
        unitConfig.DefaultDependencies = "no";
      };
    };
  };

  # Garbage Collector Setting
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 7d";

  };

}
