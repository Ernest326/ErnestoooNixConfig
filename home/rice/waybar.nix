{ lib, ... }:
let
  s = import ./settings.nix;
  p = s.palette;
  n = s.workspacesPerMonitor;

  # Workspace 6 on the middle monitor is shown as "1", and so on
  wsIds = lib.range 1 (n * builtins.length s.monitors);
  slotOf = id: toString (lib.mod (id - 1) n + 1);
in
{
  # Started by Hyprland itself (not systemd), so it never appears in Plasma
  programs.waybar = {
    enable = true;
    settings.main = {
      layer = "top";
      position = "top";
      height = 30;
      margin-top = 6;
      margin-left = 10;
      margin-right = 10;
      spacing = 6;

      modules-left = [ "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [ "tray" "pulseaudio" "network" "cpu" "memory" ];

      "hyprland/workspaces" = {
        all-outputs = false;
        format = "{icon}";
        format-icons = lib.genAttrs (map toString wsIds) (id: slotOf (lib.toInt id));
        persistent-workspaces = lib.listToAttrs (lib.imap0 (i: mon: {
          name = mon;
          value = lib.range (i * n + 1) (i * n + n);
        }) s.monitors);
      };

      clock = {
        format = "{:%H:%M}";
        format-alt = "{:%a %d %b  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰖁 muted";
        format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
        on-click = "pavucontrol";
        scroll-step = 5;
      };

      network = {
        format-ethernet = "󰈀 wired";
        format-wifi = "󰖩 {essid}";
        format-disconnected = "󰖪 offline";
        tooltip-format = "{ifname}  {ipaddr}";
        on-click = "nm-connection-editor";
      };

      cpu = {
        format = " {usage}%";
        interval = 3;
      };

      memory = {
        format = "󰍛 {percentage}%";
        interval = 5;
      };

      tray = {
        icon-size = 15;
        spacing = 8;
      };
    };

    style = ''
      * {
        font-family: "${s.font}";
        font-size: 13px;
        min-height: 0;
        border: none;
        border-radius: 0;
      }

      window#waybar {
        background: transparent;
        color: #${p.fg};
      }

      .modules-left,
      .modules-center,
      .modules-right {
        background: alpha(#${p.bg1}, 0.80);
        border: 1px solid alpha(#${p.line}, 0.9);
        border-radius: 8px;
        padding: 0 4px;
      }

      #workspaces button {
        color: #${p.muted};
        background: transparent;
        padding: 0 9px;
        margin: 3px 1px;
        border-radius: 6px;
      }

      #workspaces button.empty {
        color: #${p.line};
      }

      #workspaces button:hover {
        background: #${p.bg3};
        color: #${p.hi};
        box-shadow: none;
      }

      #workspaces button.active {
        background: #${p.fg};
        color: #${p.bg0};
      }

      #workspaces button.urgent {
        color: #${p.red};
      }

      #clock {
        color: #${p.hi};
        font-weight: bold;
        padding: 0 12px;
      }

      #pulseaudio,
      #network,
      #cpu,
      #memory,
      #tray {
        color: #${p.sub};
        padding: 0 9px;
      }

      #pulseaudio.muted,
      #network.disconnected {
        color: #${p.muted};
      }

      tooltip {
        background: #${p.bg1};
        border: 1px solid #${p.line};
        border-radius: 8px;
      }

      tooltip label {
        color: #${p.fg};
      }
    '';
  };
}
