# Shared look for the whole rice. Change a value here and every component
# (Hyprland, bar, launcher, notifications, lock screen, terminal) follows.
{
  font = "JetBrainsMono Nerd Font";

  # Monitors from left to right. Each one gets its own workspaces 1-5
  # (internally 1-5, 6-10 and 11-15).
  # Matched by make/model/serial ("desc"), not by connector name: the NVIDIA
  # driver renumbers DisplayPort connectors (DP-6 one boot, DP-3 the next).
  # Get these strings from `hyprctl monitors` (the "description" field).
  monitors = [
    { desc = "Samsung Electric Company S24B300 0x30323133"; mode = "1920x1080@60"; position = "0x0"; scale = "1"; }
    { desc = "AOC 24G1WG4 0x00038C60"; mode = "1920x1080@144"; position = "1920x0"; scale = "1"; }
    { desc = "UGD MD130FH 0x00202405"; mode = "1920x1080@60"; position = "3840x0"; scale = "1.333333"; }
  ];
  workspacesPerMonitor = 5;

  # Dark slate monochrome (hex without '#')
  palette = {
    bg0 = "0d1014"; # deepest background / wallpaper
    bg1 = "13171c"; # panels, bar, launcher
    bg2 = "1a1f26"; # raised surfaces
    bg3 = "232a32"; # hover / selection
    line = "2e3640"; # borders, separators
    muted = "545e6b"; # comments, inactive text
    sub = "7d8794"; # secondary text
    fg = "c3cad2"; # main text
    hi = "e8ecf0"; # highlights, active items

    # Desaturated accents, only for terminal colours and warnings
    red = "a97878";
    green = "86a08a";
    yellow = "b3a582";
    blue = "7f91a8";
    magenta = "9c88a3";
    cyan = "7fa0a3";
  };
}
