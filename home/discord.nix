{ ... }:
{
  # Discord with Vencord, managed by nixcord (github:4evy/nixcord).
  # Plugin list: https://4evy.github.io/nixcord/?category=vencord#sec-options
  # Unfree packages are already allowed system-wide (modules/base.nix).
  programs.nixcord = {
    enable = true;

    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };

    config.plugins = {
      # Playback controls for Spotify above the account panel
      spotifyControls = {
        enable = true;
        hoverControls = true;
      };

      # Keep deleted and edited messages visible
      messageLogger.enable = true;

      # Better screen-share quality/behaviour (useful on Wayland)
      webScreenShareFixes.enable = true;
    };
  };
}
