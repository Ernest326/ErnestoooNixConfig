{ ... }:
let
  s = import ./settings.nix;
  p = s.palette;
in
{
  # Lock screen (Super+Escape): blurred screenshot, clock and password box
  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        grace = 0;
      };

      background = [{
        monitor = "";
        path = "screenshot";
        blur_passes = 3;
        blur_size = 8;
        brightness = 0.55;
      }];

      label = [
        {
          monitor = ""; # every monitor
          text = "$TIME";
          font_family = s.font;
          font_size = 84;
          color = "rgb(${p.hi})";
          position = "0, 120";
          halign = "center";
          valign = "center";
        }
        {
          monitor = ""; # every monitor
          text = ''cmd[update:60000] date +"%A, %d %B"'';
          font_family = s.font;
          font_size = 16;
          color = "rgb(${p.sub})";
          position = "0, 40";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [{
        monitor = ""; # every monitor
        size = "280, 46";
        outline_thickness = 1;
        rounding = 8;
        inner_color = "rgba(${p.bg1}dd)";
        outer_color = "rgba(${p.line}ff)";
        check_color = "rgba(${p.sub}ff)";
        fail_color = "rgba(${p.red}ff)";
        font_color = "rgb(${p.fg})";
        font_family = s.font;
        placeholder_text = "password";
        fail_text = "$PAMFAIL";
        fade_on_empty = false;
        dots_spacing = 0.3;
        position = "0, -60";
        halign = "center";
        valign = "center";
      }];
    };
  };

  # Idle: lock after 10 min, screens off after 11 min. No auto-suspend.
  # Started by Hyprland (not systemd) so it never runs in Plasma.
  xdg.configFile."hypr/hypridle.conf".text = ''
    general {
        lock_cmd = pidof hyprlock || hyprlock
        before_sleep_cmd = loginctl lock-session
        after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
    }

    listener {
        timeout = 600
        on-timeout = loginctl lock-session
    }

    listener {
        timeout = 660
        on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'
        on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = "on" })'
    }
  '';
}
