{ ... }:
{
  programs.plasma = {
    enable = true;

    # 5 virtual desktops in a single row
    kwin.virtualDesktops = {
      number = 5;
      rows = 1;
    };

    # Plasma 6.7+: switch virtual desktops independently on each monitor
    # (System Settings > Virtual Desktops > "Switch desktops independently
    # for each screen"). Meta+1-5 then only changes the active monitor.
    configFile.kwinrc.Windows.PerOutputVirtualDesktops = true;

    shortcuts = {
      kwin = {
        "Switch to Desktop 1" = "Meta+1";
        "Switch to Desktop 2" = "Meta+2";
        "Switch to Desktop 3" = "Meta+3";
        "Switch to Desktop 4" = "Meta+4";
        "Switch to Desktop 5" = "Meta+5";

        # Close the focused window
        "Window Close" = [ "Meta+Q" "Alt+F4" ];
      };

      # Plasma binds Meta+1..9 to task manager entries and Meta+Q to
      # activities by default; free them up so they don't conflict.
      plasmashell = {
        "activate task manager entry 1" = [ ];
        "activate task manager entry 2" = [ ];
        "activate task manager entry 3" = [ ];
        "activate task manager entry 4" = [ ];
        "activate task manager entry 5" = [ ];
        "manage activities" = [ ];
      };
    };

    # Meta+Enter -> terminal
    hotkeys.commands."launch-terminal" = {
      name = "Launch Terminal";
      key = "Meta+Return";
      command = "kitty";
    };
  };
}
