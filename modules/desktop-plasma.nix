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
}
