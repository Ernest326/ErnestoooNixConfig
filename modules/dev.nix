{ pkgs, ... }:
{
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    neovim
    vscode
    claude-code
    btop
    gh

    nodejs_26
    pnpm
    gcc
    jre
    python3
    uv
    #podman - Dont need it atm, may add it in later or docker
  ];
}
