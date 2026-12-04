{ config, pkgs, ... }:

let
  wallpaperPath = ../../dotfiles/bg/nix-girl2.png;
  swaybg = "${pkgs.swaybg}/bin/swaybg";
  waybar = "${pkgs.waybar}/bin/waybar";
  # Hyprland session used to test lookapp blur (kunkka19xx/look#734).
  # Plain config file like niri.nix, so the module is easy to swap.
in
{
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
    exec-once = ${waybar}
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
    bind = $mod SHIFT, F, exec, firefox
    bind = $mod SHIFT, Q, killactive
    bind = $mod SHIFT, Space, togglefloating
    bind = $mod, F, fullscreen
    bind = $mod SHIFT, E, exit
    bind = $mod ALT, L, exec, swaylock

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
