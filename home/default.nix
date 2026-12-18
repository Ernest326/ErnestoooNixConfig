{ pkgs, username, ... }:
{
  imports = [ ./shell.nix ./plasma.nix ./discord.nix ./rice ];

  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";   # same rule as the system: never change it
  };

  programs.git.settings.user = {
    name = "Ernest";
    email = "ernest326648@gmail.com";
  };

  home.packages = with pkgs; [
    # discord is installed (with Vencord) by nixcord in ./discord.nix
    spotify
    fastfetch
    telegram-desktop
    photocraft
  ];

  programs.git.enable = true;
  programs.home-manager.enable = true;
}
