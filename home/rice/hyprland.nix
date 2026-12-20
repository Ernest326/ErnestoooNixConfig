{ pkgs, lib, ... }:
let
  s = import ./settings.nix;
  p = s.palette;

  # Soft radial slate gradient with a little grain (stops colour banding)
  wallpaper = pkgs.runCommand "slate-wallpaper.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick -size 1920x1080 radial-gradient:'#1e252e'-'#${p.bg0}' \
      -attenuate 0.12 +noise Gaussian -depth 8 $out
  '';

  # Super+Shift+Escape: small lock / logout / reboot / shutdown menu
  powerMenu = pkgs.writeShellScript "power-menu" ''
    choice=$(printf '󰌾  Lock\n󰍃  Log out\n󰜉  Reboot\n󰐥  Shut down\n' \
      | ${pkgs.fuzzel}/bin/fuzzel --dmenu --lines 4 --width 18 --prompt "")
    case "$choice" in
      *Lock)       loginctl lock-session ;;
      *"Log out")  uwsm stop ;;
      *Reboot)     systemctl reboot ;;
      *"Shut down") systemctl poweroff ;;
    esac
  '';

  sessionEnv = {
    AQ_DRM_DEVICES = "/dev/dri/nvidia-dgpu:/dev/dri/amd-igpu"; # render on NVIDIA
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    QT_QPA_PLATFORMTHEME = "kde"; # KDE apps use the Breeze Dark colours
    XDG_MENU_PREFIX = "plasma-"; # Dolphin's "Open with" menu
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "24";
    HYPRCURSOR_SIZE = "24";
  };

  # Settings for X11/XWayland apps (Steam, Unity, Electron, Java). Normal
  # 96 DPI (DPI x 1024), plus the same theme, icons, cursor and font as the
  # rest of the rice. Without this, KDE's xsettingsd advertised 1.35x DPI
  # (from Plasma's monitor scale) and those apps rendered 35% too big.
  xsettings = pkgs.writeText "xsettingsd-hyprland.conf" ''
    Xft/DPI 98304
    Gdk/UnscaledDPI 98304
    Gdk/WindowScalingFactor 1
    Xft/Antialias 1
    Xft/Hinting 1
    Xft/HintStyle "hintslight"
    Xft/RGBA "rgb"
    Net/ThemeName "adw-gtk3-dark"
    Net/IconThemeName "Papirus-Dark"
    Gtk/CursorThemeName "Bibata-Modern-Classic"
    Gtk/CursorThemeSize 24
    Gtk/FontName "${s.font} 10"
  '';

  # Apps started with `uwsm app` get their environment from the systemd user
  # session, so copy the session variables there first, then start the shell.
  autostart = pkgs.writeShellScript "hyprland-autostart" ''
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd \
      WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE \
      ${lib.concatStringsSep " " (lib.attrNames sessionEnv)}

    uwsm app -- ${pkgs.xsettingsd}/bin/xsettingsd -c ${xsettings} &
    uwsm app -- swaybg -m fill -i ${wallpaper} &
    uwsm app -- waybar &
    uwsm app -- ${pkgs.hyprpolkitagent}/libexec/hyprpolkitagent &
    uwsm app -- hypridle &
    uwsm app -- nm-applet --indicator &
    uwsm app -- wl-paste --watch cliphist store &
    wait
  '';

  luaList = xs: "{ " + lib.concatMapStringsSep ", " (x: ''"${x}"'') xs + " }";
in
{
  home.packages = with pkgs; [
    grimblast # screenshots
    wl-clipboard
    cliphist # clipboard history
    playerctl
    pavucontrol
    networkmanagerapplet
    swaybg
    hyprpolkitagent
    hypridle
    libnotify
  ];

  # Environment for the Hyprland session only (Plasma is unaffected).
  # Written for both login entries: "Hyprland (uwsm-managed)" reads the uwsm
  # file; plain "Hyprland" gets the same values from hyprland.lua below.
  xdg.configFile."uwsm/env-hyprland".text =
    lib.concatStrings (lib.mapAttrsToList (k: v: "export ${k}=${v}\n") sessionEnv);

  wayland.windowManager.hyprland = {
    enable = true;
    # Use the Hyprland and portal installed by modules/desktop-hyprland.nix
    package = null;
    portalPackage = null;
    # UWSM manages the session; HM's own systemd integration would end it
    systemd.enable = false;
    configType = "lua";

    extraConfig = ''
      local mainMod  = "SUPER"
      local terminal = "uwsm app -- kitty"

      ------------------
      ---- MONITORS ----
      ------------------
${lib.concatMapStrings (m: ''
      hl.monitor({ output = "desc:${m.desc}", mode = "${m.mode}", position = "${m.position}", scale = ${m.scale} })
'') s.monitors}      hl.monitor({ output = "", mode = "preferred", position = "auto-right", scale = 1 })

      ---------------------
      ---- ENVIRONMENT ----
      ---------------------
      -- Same values as ~/.config/uwsm/env-hyprland, so the plain "Hyprland"
      -- login entry works too
${lib.concatStrings (lib.mapAttrsToList (k: v: ''
      hl.env("${k}", "${v}")
'') sessionEnv)}
      -------------------
      ---- AUTOSTART ----
      -------------------
      hl.on("hyprland.start", function()
          hl.exec_cmd("${autostart}")
      end)

      -----------------------
      ---- LOOK AND FEEL ----
      -----------------------
      hl.config({
          general = {
              gaps_in     = 4,
              gaps_out    = 10,
              border_size = 2,
              col = {
                  active_border   = { colors = { "rgba(${p.hi}dd)", "rgba(${p.muted}dd)" }, angle = 45 },
                  inactive_border = "rgba(${p.line}aa)",
              },
              resize_on_border = true,
              layout = "dwindle",
          },

          decoration = {
              rounding       = 8,
              rounding_power = 2,

              -- Slight transparency; fullscreen (games, video) stays opaque
              active_opacity     = 0.95,
              inactive_opacity   = 0.88,
              fullscreen_opacity = 1.0,

              shadow = {
                  enabled      = true,
                  range        = 14,
                  render_power = 3,
                  color        = 0x66000000,
              },

              blur = {
                  enabled  = true,
                  size     = 6,
                  passes   = 3,
                  noise    = 0.02,
                  vibrancy = 0.1,
                  popups   = true,
              },
          },

          animations = { enabled = true },
          dwindle    = { preserve_split = true },

          misc = {
              disable_hyprland_logo    = true,
              disable_splash_rendering = true,
              force_default_wallpaper  = 0,
              background_color         = 0x${p.bg0},
          },

          input = {
              kb_layout    = "gb",
              follow_mouse = 1,
              sensitivity  = 0,
          },
      })

      -- Calm, quick animations
      hl.curve("smooth", { type = "bezier", points = { {0.25, 0.1}, {0.25, 1} } })
      hl.curve("snappy", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.0} } })
      hl.animation({ leaf = "global",     enabled = true, speed = 8,   bezier = "smooth" })
      hl.animation({ leaf = "windowsIn",  enabled = true, speed = 3.5, bezier = "snappy", style = "popin 92%" })
      hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5, bezier = "smooth", style = "popin 92%" })
      hl.animation({ leaf = "windowsMove",enabled = true, speed = 3.5, bezier = "snappy" })
      hl.animation({ leaf = "fade",       enabled = true, speed = 3,   bezier = "smooth" })
      hl.animation({ leaf = "border",     enabled = true, speed = 5,   bezier = "smooth" })
      hl.animation({ leaf = "layers",     enabled = true, speed = 3,   bezier = "snappy", style = "fade" })
      hl.animation({ leaf = "workspaces", enabled = true, speed = 3.5, bezier = "snappy", style = "slide" })

      ------------------------------------
      ---- PER-MONITOR WORKSPACES 1-5 ----
      ------------------------------------
      -- Monitor N owns workspaces (N-1)*5+1 .. N*5. Super+1-5 and
      -- Super+Scroll only ever act on the monitor that has focus.
      local monitors   = ${luaList (map (m: m.desc) s.monitors)}
      local perMonitor = ${toString s.workspacesPerMonitor}

      -- Persistent, so each monitor always has its 5 workspaces (the bar
      -- shows them without needing to know any monitor names)
      for i, desc in ipairs(monitors) do
          for slot = 1, perMonitor do
              hl.workspace_rule({
                  workspace  = tostring((i - 1) * perMonitor + slot),
                  monitor    = "desc:" .. desc,
                  default    = (slot == 1),
                  persistent = true,
              })
          end
      end

      local function base()
          local m = hl.get_active_monitor()
          if not m then return 0 end
          for i, desc in ipairs(monitors) do
              if m.description == desc then return (i - 1) * perMonitor end
          end
          return (#monitors + m.id) * perMonitor -- an unknown extra monitor
      end

      local function currentSlot()
          local ws, b = hl.get_active_workspace(), base()
          if ws and ws.id and ws.id > b and ws.id <= b + perMonitor then
              return ws.id - b
          end
          return 1
      end

      local function focusSlot(slot)
          hl.dispatch(hl.dsp.focus({ workspace = base() + slot }))
      end

      local function step(delta)
          focusSlot((currentSlot() - 1 + delta) % perMonitor + 1)
      end

      for slot = 1, perMonitor do
          hl.bind(mainMod .. " + " .. slot, function() focusSlot(slot) end)
          hl.bind(mainMod .. " + SHIFT + " .. slot, function()
              hl.dispatch(hl.dsp.window.move({ workspace = base() + slot }))
          end)
      end

      hl.bind(mainMod .. " + mouse_down",   function() step(1) end)
      hl.bind(mainMod .. " + mouse_up",     function() step(-1) end)
      hl.bind(mainMod .. " + CTRL + right", function() step(1) end)
      hl.bind(mainMod .. " + CTRL + left",  function() step(-1) end)

      ---------------------
      ---- KEYBINDINGS ----
      ---------------------
      hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
      hl.bind(mainMod .. " + Space",  hl.dsp.exec_cmd("fuzzel"))
      hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd("uwsm app -- dolphin"))
      hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("uwsm app -- firefox"))
      hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu --prompt '󰅌  ' | cliphist decode | wl-copy"))
      hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
      hl.bind(mainMod .. " + T",      hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))
      hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("loginctl lock-session"))
      hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exec_cmd("${powerMenu}"))

      -- Scratchpad
      hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("scratch"))
      hl.bind("SHIFT + ALT + S",         hl.dsp.window.move({ workspace = "special:scratch" }))

      -- Focus / move windows
      for _, dir in ipairs({ "left", "right", "up", "down" }) do
          hl.bind(mainMod .. " + " .. dir,             hl.dsp.focus({ direction = dir }))
          hl.bind(mainMod .. " + SHIFT + " .. dir,     hl.dsp.window.move({ direction = dir }))
      end

      -- Mouse: Super+drag moves, Super+right-drag resizes
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- Screenshots (saved to ~/Pictures and copied to the clipboard)
      hl.bind("Print",         hl.dsp.exec_cmd("grimblast --notify copysave area"))
      hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast --notify copysave output"))
      hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grimblast --notify --freeze copysave area"))

      -- Media keys
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
      hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
      hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
      hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

      ----------------------
      ---- WINDOW RULES ----
      ----------------------
      -- Games, video and kitty stay fully opaque (kitty does its own
      -- background transparency, which keeps text crisp)
      hl.window_rule({
          name    = "opaque-apps",
          match   = { class = "^(steam_app_.*|gamescope|mpv|vlc|kitty)$" },
          opacity = "1.0 override 1.0 override",
      })

      -- Don't lock or blank the screen while something is fullscreen
      -- (games played with a controller produce no keyboard/mouse input)
      hl.window_rule({
          name         = "idle-inhibit-fullscreen",
          match        = { class = ".*" },
          idle_inhibit = "fullscreen",
      })

      hl.window_rule({
          name  = "float-utilities",
          match = { class = "^(org.pulseaudio.pavucontrol|nm-connection-editor|hyprpolkitagent|org.kde.polkit-kde-authentication-agent-1)$" },
          float = true,
      })

      hl.window_rule({
          name           = "suppress-maximize-events",
          match          = { class = ".*" },
          suppress_event = "maximize",
      })

      hl.window_rule({
          name  = "fix-xwayland-drags",
          match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
          no_focus = true,
      })

      -- Blur behind the bar, launcher and notifications
      hl.layer_rule({
          name  = "blur-shell",
          match = { namespace = "^(waybar|launcher|notifications)$" },
          blur  = true,
          ignore_alpha = 0.2,
      })
    '';
  };
}
