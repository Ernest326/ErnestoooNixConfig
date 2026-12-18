{ pkgs, ... }:
{
  # Hyprland session (shown at the SDDM login screen next to Plasma).
  # UWSM runs it as a proper systemd session, which is the most stable setup.
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # PAM entry so hyprlock can unlock the screen
  programs.hyprlock.enable = true;

  # GTK file pickers etc. inside Hyprland (Plasma keeps using the KDE portal)
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.hyprland.default = [ "hyprland" "gtk" ];
  };

  # Electron/Chromium apps (Discord, VS Code) run natively on Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Stable names for the two GPUs. The right monitor is plugged into the
  # motherboard (AMD iGPU); Hyprland is told to render on the NVIDIA card
  # first. cardN numbers can change between boots, these names can't.
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card*", ENV{DEVTYPE}=="drm_minor", ATTRS{vendor}=="0x10de", SYMLINK+="dri/nvidia-dgpu"
    SUBSYSTEM=="drm", KERNEL=="card*", ENV{DEVTYPE}=="drm_minor", ATTRS{vendor}=="0x1002", SYMLINK+="dri/amd-igpu"
  '';

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
