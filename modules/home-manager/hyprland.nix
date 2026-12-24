{ config, pkgs, ... }:

let
  browser = config.home.sessionVariables.BROWSER or "firefox";
  wallpaperPath = ../../dotfiles/bg/girl_buildings_city_1060155_1920x1080.jpg;
  swaybg = "${pkgs.swaybg}/bin/swaybg";
  waybar = "${pkgs.waybar}/bin/waybar";
  wallpaperDir = ../../dotfiles/bg;
  waybarConfig = "${config.xdg.configHome}/waybar/hyprland.json";
  # Reuse the niri bar (same modules on the right), swapping only the IPC modules.
  niriBar = builtins.fromJSON config.xdg.configFile."waybar/niri.json".text;
  hyprBar =
    (removeAttrs niriBar [ "niri/workspaces" "niri/window" ])
    // {
      modules-left = [ "hyprland/workspaces" "hyprland/window" ];
      "hyprland/workspaces" = {
        all-outputs = true;
        disable-scroll = true;
        format = "{id}";
      };
      "hyprland/window".format = "{title}";
    };
  randomWallpaper = pkgs.writeShellScript "hypr-random-wallpaper" ''
    pkill swaybg
    exec ${swaybg} -i "$(find ${wallpaperDir} -type f | shuf -n1)" -m fill
  '';
  # Same toggle as niri.nix / sway.nix (showmethekey keycast).
  keycastToggle = pkgs.writeShellScript "keycast-toggle" ''
    if pgrep -f showmethekey-gtk >/dev/null; then
      pkill -f showmethekey-gtk
    else
      exec ${pkgs.callPackage ../../pkgs/showmethekey.nix { }}/bin/showmethekey-gtk -A -C
    fi
  '';
  # Hyprland session used to test lookapp blur (kunkka19xx/look#734).
  # Plain config file like niri.nix, so the module is easy to swap.
in
{
  xdg.configFile."waybar/hyprland.json".text = builtins.toJSON hyprBar;

  xdg.configFile."hypr/hyprland.conf".text = ''
    monitor = eDP-1, preferred, 0x0, 1
    monitor = HDMI-A-1, 1920x1080@60, 1920x0, 1

    env = GTK_IM_MODULE,

    exec-once = fcitx5 --replace
    exec-once = dunst
    exec-once = udiskie --tray
    exec-once = blueman-applet
    exec-once = nm-applet
    exec-once = env LOOK_NO_LAYER_SHELL=1 lookapp
    exec-once = ${waybar} -c ${waybarConfig}
    exec-once = ${swaybg} -i ${wallpaperPath} -m fill

    input {
        kb_layout = us
        kb_options = caps:escape
        follow_mouse = 1
        touchpad {
            natural_scroll = true
            tap-to-click = true
        }
    }

    general {
        gaps_in = 4
        gaps_out = 8
        border_size = 2
    }

    decoration {
        rounding = 10
        blur {
            enabled = true
            size = 8
            passes = 3
            new_optimizations = true
        }
    }

    # Blur behind lookapp. Hyprland >= 0.53 layerrule syntax.
    layerrule = blur on, match:namespace ^lookapp$
    layerrule = ignore_alpha 0.2, match:namespace ^lookapp$
    windowrule = float on, match:class ^lookapp$

    $mod = SUPER

    bind = $mod, Return, exec, ghostty
    bind = $mod, D, exec, fuzzel
    bind = ALT, Space, exec, ${pkgs.glib}/bin/gdbus call --session --dest com.look.Desktop --object-path /com/look/Desktop --method com.look.Desktop.Toggle
    bind = $mod SHIFT, F, exec, ${browser}
    bind = $mod SHIFT, Q, killactive
    bind = $mod SHIFT, Space, togglefloating
    bind = $mod, F, fullscreen
    bind = $mod SHIFT, E, exit
    bind = $mod ALT, L, exec, swaylock
    bind = $mod SHIFT, N, exec, ${randomWallpaper}
    bind = $mod SHIFT, C, exec, ${keycastToggle}
    bind = $mod SHIFT, D, exec, zathura
    bind = $mod SHIFT, P, exec, wdisplays
    bind = $mod, V, togglefloating
    bind = $mod, B, exec, hyprctl dispatch togglestatusbar
    bind = $mod, Print, exec, grim - | wl-copy
    bind = $mod SHIFT, S, exec, grim -g "$(slurp)" - | wl-copy
    bind = $mod SHIFT, Print, exec, grim -o $(hyprctl activewindow -j | jq -r '.address') - | wl-copy

    bindel = , XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
    bindel = , XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 6%-
    bindl = , XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    bindel = , XF86MonBrightnessUp, exec, brightnessctl set +5%
    bindel = , XF86MonBrightnessDown, exec, brightnessctl set 5%-

    bind = $mod, H, movefocus, l
    bind = $mod, L, movefocus, r
    bind = $mod, K, movefocus, u
    bind = $mod, J, movefocus, d
    bindm = $mod, mouse:272, movewindow
    bindm = $mod, mouse:273, resizewindow

    bind = $mod, 1, workspace, 1
    bind = $mod SHIFT, 1, movetoworkspace, 1
    bind = $mod, 2, workspace, 2
    bind = $mod SHIFT, 2, movetoworkspace, 2
    bind = $mod, 3, workspace, 3
    bind = $mod SHIFT, 3, movetoworkspace, 3
    bind = $mod, 4, workspace, 4
    bind = $mod SHIFT, 4, movetoworkspace, 4
    bind = $mod, 5, workspace, 5
    bind = $mod SHIFT, 5, movetoworkspace, 5
    bind = $mod, 6, workspace, 6
    bind = $mod SHIFT, 6, movetoworkspace, 6
    bind = $mod, 7, workspace, 7
    bind = $mod SHIFT, 7, movetoworkspace, 7
    bind = $mod, 8, workspace, 8
    bind = $mod SHIFT, 8, movetoworkspace, 8
    bind = $mod, 9, workspace, 9
    bind = $mod SHIFT, 9, movetoworkspace, 9
  '';
}
