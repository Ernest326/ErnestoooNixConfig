{ ... }:
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [ "git" "sudo" ];
    };

    shellAliases = {
      rebuild = "nh os switch";
      update = "nh os switch --update";
    };
  };

  programs.kitty.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
