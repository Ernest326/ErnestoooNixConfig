{ pkgs, username, ... }:
{
  # Needed before zsh can be used as a login shell
  programs.zsh.enable = true;

  users.users.${username} = {
    isNormalUser = true;
    description = "Ernestooo";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.zsh;
  };
}
