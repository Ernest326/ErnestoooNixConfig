{ ... }:
let
  s = import ./settings.nix;
  p = s.palette;
in
{
  # App launcher (Super+Space), also used for clipboard history and power menu
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "${s.font}:size=12";
        prompt = ''"❯ "'';
        terminal = "kitty";
        launch-prefix = "uwsm app --";
        icon-theme = "Papirus-Dark";
        layer = "overlay";
        width = 36;
        lines = 10;
        horizontal-pad = 20;
        vertical-pad = 14;
        inner-pad = 8;
      };
      colors = {
        background = "${p.bg1}e6";
        text = "${p.fg}ff";
        prompt = "${p.sub}ff";
        placeholder = "${p.muted}ff";
        input = "${p.hi}ff";
        match = "${p.hi}ff";
        selection = "${p.bg3}ff";
        selection-text = "${p.hi}ff";
        selection-match = "ffffffff";
        border = "${p.line}ff";
      };
      border = {
        width = 1;
        radius = 8;
      };
    };
  };

  # Notifications (Plasma keeps its own notification popups)
  services.mako = {
    enable = true;
    settings = {
      font = "${s.font} 10";
      background-color = "#${p.bg1}e6";
      text-color = "#${p.fg}";
      border-color = "#${p.line}";
      progress-color = "over #${p.bg3}";
      border-size = 1;
      border-radius = 8;
      padding = "12";
      margin = "10";
      width = 360;
      anchor = "top-right";
      default-timeout = 5000;
      icons = true;
      max-icon-size = 40;

      "urgency=critical" = {
        border-color = "#${p.red}";
        default-timeout = 0;
      };
    };
  };
}
