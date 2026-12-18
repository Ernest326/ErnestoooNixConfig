{ pkgs, ... }:
{
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    neovim
    vscode
    claude-code
  ];
}
