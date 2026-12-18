{ pkgs, ... }:
let
  s = import ./settings.nix;
  p = s.palette;
in
{
  # GTK apps: dark Adwaita-style theme, Papirus icons, Nerd Font
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    font = {
      name = s.font;
      size = 10;
    };
    # Owning gtk.css (read-only) stops KDE from rewriting it. KDE rewriting
    # it while GTK apps watch it crashed waybar, nm-applet and Discord.
    gtk3.extraCss = "/* managed by home-manager (home/rice/theme.nix) */";
    gtk4.extraCss = "/* managed by home-manager (home/rice/theme.nix) */";
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Qt/KDE apps (Dolphin, Kate) read these in both Hyprland and Plasma
  programs.plasma = {
    # KDE's GTK-sync module (kded "gtkconfig") rewrites the GTK theme files
    # whenever a KDE app starts its background service. GTK is managed by
    # Home Manager above, so it's switched off.
    configFile.kded6rc."Module-gtkconfig".autoload = false;

    workspace = {
      colorScheme = "BreezeDark";
      iconTheme = "Papirus-Dark";
      cursor = {
        theme = "Bibata-Modern-Classic";
        size = 24;
      };
    };
    fonts = {
      general = { family = s.font; pointSize = 10; };
      fixedWidth = { family = s.font; pointSize = 10; };
      small = { family = s.font; pointSize = 8; };
      toolbar = { family = s.font; pointSize = 10; };
      menu = { family = s.font; pointSize = 10; };
      windowTitle = { family = s.font; pointSize = 10; };
    };
  };

  # Terminal: slate colours, own background transparency (blurred by Hyprland)
  programs.kitty = {
    font = {
      name = s.font;
      size = 11;
    };
    settings = {
      background_opacity = "0.85";
      window_padding_width = 10;
      confirm_os_window_close = 0;
      cursor_shape = "beam";
      tab_bar_style = "powerline";
      tab_powerline_style = "round";

      foreground = "#${p.fg}";
      background = "#${p.bg0}";
      selection_foreground = "#${p.hi}";
      selection_background = "#${p.bg3}";
      cursor = "#${p.hi}";
      cursor_text_color = "#${p.bg0}";
      url_color = "#${p.sub}";

      active_tab_foreground = "#${p.bg0}";
      active_tab_background = "#${p.fg}";
      inactive_tab_foreground = "#${p.sub}";
      inactive_tab_background = "#${p.bg2}";
      tab_bar_background = "#${p.bg0}";
      active_border_color = "#${p.sub}";
      inactive_border_color = "#${p.line}";

      color0 = "#${p.bg2}";
      color8 = "#${p.muted}";
      color1 = "#${p.red}";
      color9 = "#c08f8f";
      color2 = "#${p.green}";
      color10 = "#9db8a1";
      color3 = "#${p.yellow}";
      color11 = "#c8bb98";
      color4 = "#${p.blue}";
      color12 = "#97a9bf";
      color5 = "#${p.magenta}";
      color13 = "#b39fba";
      color6 = "#${p.cyan}";
      color14 = "#96b7ba";
      color7 = "#${p.fg}";
      color15 = "#${p.hi}";
    };
  };
}
