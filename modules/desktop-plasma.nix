{ ... }:
{
  services.xserver.enable = true;

  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Keymap for X11 / the login screen
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  programs.firefox.enable = true;

  # KDE's GTK-sync module (kded "gtkconfig") rewrites ~/.gtkrc-2.0 and the
  # GTK colour files whenever a KDE app starts KDE's background service, even
  # with autoload disabled. Running GTK apps (waybar, nm-applet, Discord) then
  # crash, and Home Manager's files get replaced. Home Manager manages GTK
  # theming (home/rice/theme.nix), so ship kde-gtk-config without that module
  # and its theme-migration script. Files are copied, nothing is recompiled.
  nixpkgs.overlays = [
    (final: prev: {
      kdePackages = prev.kdePackages.overrideScope (kfinal: kprev: {
        kde-gtk-config = prev.runCommand "kde-gtk-config-no-sync-${kprev.kde-gtk-config.version}" { } ''
          cp -a ${kprev.kde-gtk-config} $out
          chmod -R u+w $out
          rm $out/lib/qt-6/plugins/kf6/kded/gtkconfig.so
          rm $out/share/kconf_update/gtkconfig.upd
        '';
      });
    })
  ];
}
