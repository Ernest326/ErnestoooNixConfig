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
    blender
    unityhub
    fastfetch
    telegram-desktop
    photocraft
    libreoffice
  ];

  programs.git.enable = true;

  # GitHub CLI. Home Manager makes ~/.config/git/config read-only, so
  # `gh auth setup-git` can't write the credential helper itself; this adds
  # it declaratively (git uses `gh auth git-credential` for github.com).
  # The login token stays in ~/.config/gh/hosts.yml, which remains writable.
  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
    settings.git_protocol = "https";
  };
  programs.home-manager.enable = true;
}
