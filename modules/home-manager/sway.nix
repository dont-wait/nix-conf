{
  config,
  lib,
  pkgs,
  ...
}:
let
  mod = "Mod4";
  browser = config.home.sessionVariables.BROWSER or "firefox";
  wallpaperPath = "$HOME/Documents/git/nix-conf/dotfiles/bg/girl_buildings_city_1060155_1920x1080.jpg";
  scratchpadToggle = pkgs.writeShellScript "sway-scratchpad-toggle" ''
    set -eu

    if ${pkgs.sway}/bin/swaymsg -t get_tree | ${pkgs.jq}/bin/jq -e '
      .. | objects | select(.scratchpad_state? and .scratchpad_state != "none")
    ' >/dev/null; then
      exec ${pkgs.sway}/bin/swaymsg scratchpad show
    fi

    exec ${pkgs.sway}/bin/swaymsg 'floating enable, resize set 1280px 1080px, move position center, move scratchpad'
  '';
  # showmethekey toggle (keycast). See the note in niri.nix; the package comes
  # from pkgs/showmethekey.nix so the layer-shell patch and schema defaults
  # match the copy installed in environment.systemPackages.
  keycastToggle = pkgs.writeShellScript "keycast-toggle" ''
    if pgrep -f showmethekey-gtk >/dev/null; then
      pkill -f showmethekey-gtk
    else
      exec ${pkgs.callPackage ../../pkgs/showmethekey.nix { }}/bin/showmethekey-gtk -A -C
    fi
  '';
in
{
  programs.swaylock = {
    enable = true;
    settings = {
      color = "1e1e2e";
      font = "JetBrainsMono Nerd Font";
      indicator-idle-visible = false;
      indicator-radius = 100;
      line-color = "89b4fa";
      ring-color = "313244";
      inside-color = "1e1e2e";
      text-color = "cdd6f4";
      separator-color = "00000000";
      grace = 2;
      fade-in = 0.2;
      show-failed-attempts = true;
    };
  };

  services.swayidle = {
    enable = true;
    events = {
      before-sleep = "swaylock -f";
      lock = "swaylock -f";
    };
    timeouts = [
      {
        timeout = 300;
        command = "swaylock -f";
      }
      {
        timeout = 1800;
        command = "systemctl suspend";
      }
    ];
  };

  wayland.windowManager.sway = {
    enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
    checkConfig = false;
    config = {
      modifier = mod;
      bars = [ ];
      gaps = {
        inner = 4;
        outer = 3;
      };
      terminal = "ghostty";

      input = {
        "*" = {
          xkb_layout = "us";
          xkb_options = "caps:escape";
        };

        "type:touchpad" = {
          tap = "enabled";
          tap_button_map = "lrm";
          natural_scroll = "enabled";
        };
      };

      keybindings = lib.mkOptionDefault {
        # Terminal
        "${mod}+Return" = "exec ghostty";

        # App shortcuts
        "${mod}+Shift+f" = "exec ${browser}";
        "${mod}+Shift+d" = "exec zathura";
        "${mod}+Shift+t" = "exec bash $HOME/.config/zathura/change-theme.bash";
        "${mod}+Shift+m" =
          "exec bash -c 'ghostty --title=kew-player -e bash -c \"kew all shuffle\" & sleep 0.5 && swaymsg \"[title=kew-player] move to workspace 9\"'";
        "${mod}+d" = "exec dmenu_run";

        # Window control
        "${mod}+Shift+q" = "kill";
        "${mod}+r" = "reload";
        "${mod}+Shift+r" = "exec bash -c 'pkill waybar 2>/dev/null; waybar &; swaymsg reload'";
        "${mod}+Shift+e" = "exec swaymsg exit";
        "${mod}+Shift+p" = "exec wdisplays";

        # Fullscreen & floating
        "${mod}+f" = "fullscreen toggle";
        "${mod}+Shift+space" = "floating toggle";

        # Scratchpad
        "${mod}+minus" = "exec ${scratchpadToggle}";
        "${mod}+Shift+minus" = "move scratchpad";

        # Focus (vim style)
        "${mod}+h" = "focus left";
        "${mod}+j" = "focus down";
        "${mod}+k" = "focus up";
        "${mod}+l" = "focus right";

        # Move window
        "${mod}+Shift+h" = "move left";
        "${mod}+Shift+j" = "move down";
        "${mod}+Shift+k" = "move up";
        "${mod}+Shift+l" = "move right";

        # Resize
        "${mod}+Ctrl+h" = "resize shrink width 10px";
        "${mod}+Ctrl+l" = "resize grow width 10px";
        "${mod}+Ctrl+j" = "resize shrink height 10px";
        "${mod}+Ctrl+k" = "resize grow height 10px";

        # Workspaces
        "${mod}+1" = "workspace 1";
        "${mod}+2" = "workspace 2";
        "${mod}+3" = "workspace 3";
        "${mod}+4" = "workspace 4";
        "${mod}+5" = "workspace 5";

        "${mod}+Shift+1" = "move container to workspace 1";
        "${mod}+Shift+2" = "move container to workspace 2";
        "${mod}+Shift+3" = "move container to workspace 3";
        "${mod}+Shift+4" = "move container to workspace 4";
        "${mod}+Shift+5" = "move container to workspace 5";

        # Multi-monitor
        "${mod}+F1" = "output eDP-1 enable, output HDMI-A-1 disable";
        "${mod}+F2" = "output HDMI-A-1 enable, output eDP-1 disable";
        "${mod}+F3" = "focus output eDP-1";
        "${mod}+F4" = "focus output HDMI-A-1";
        "${mod}+F5" = "output eDP-1 enable, output HDMI-A-1 enable";
        "${mod}+F6" = "output eDP-1 enable, output HDMI-A-1 enable; exec wl-mirror eDP-1";
        "${mod}+Shift+F1" = "move container to output eDP-1";
        "${mod}+Shift+F2" = "move container to output HDMI-A-1";

        # Screenshot
        "${mod}+Shift+s" = "exec bash -c 'grim -g \"$(slurp)\" - | wl-copy'";

        # On-screen keys (keycast); Shift+s is taken by the screenshot above.
        "${mod}+Shift+c" = "exec ${keycastToggle}";

        # Random wallpaper
        "${mod}+Shift+n" =
          "exec bash -c 'swaymsg output \"*\" bg \"$(find $HOME/Documents/git/nix-conf/dotfiles/bg -type f | shuf -n1)\" fill'";

        # Audio
        "XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
        "XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 6%-";
        "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";

        # Brightness
        "XF86MonBrightnessUp" = "exec --no-startup-id brightnessctl set +5%";
        "XF86MonBrightnessDown" = "exec --no-startup-id brightnessctl set 5%-";

        # Waybar toggle
        "${mod}+b" = "exec pkill -SIGUSR1 waybar";

        # Bluetooth
        "${mod}+Shift+b" = "exec blueman-manager";
      };

    };

    extraConfig = ''
      # SwayFX blur, corners and shadows
      blur enable
      blur_passes 2
      blur_radius 4
      blur_noise 0.025
      blur_brightness 1
      layer_effects "waybar" blur disable
      layer_effects "lookapp" {
        blur enable
        blur_ignore_transparent enable
      }
      layer_effects "keycast" {
        blur enable
        blur_ignore_transparent enable
      }

      corner_radius 21
      shadows enable
      shadow_blur_radius 20
      shadow_color #00000080
      shadow_offset 0 4

      # Window rules
      default_border pixel 1
      workspace 1 output eDP-1
      for_window [app_id="^(ghostty|wezterm)$"] border none move to workspace 1
      for_window [class=".*"] border pixel 0
      for_window [app_id="^(firefox|brave-browser)$"] move to workspace 2
      for_window [class="^(firefox|Brave-browser)$"] move to workspace 2
      for_window [app_id="^spotify$"] move to workspace 8
      for_window [class="^Spotify$"] move to workspace 8
      for_window [app_id="^(discord|discord-ptb)$"] move to workspace 9
      for_window [class="^(Discord|discord|discord-ptb)$"] move to workspace 9
      for_window [title="kew-player"] move to workspace 9

      for_window [app_id="wshowkeys"] floating enable
      for_window [app_id="wshowkeys"] move position 1600 900
      # Font
      font pango:Inconsolata Nerd Font Mono 16

      # Wallpaper
      output * bg ${wallpaperPath} fill

      # Autostart
      exec udiskie --tray
      exec lookapp
      exec dunst
      exec blueman-applet
      exec nm-applet
      exec waybar
      exec fcitx5
      exec swaymsg workspace 1
    '';
  };
}
