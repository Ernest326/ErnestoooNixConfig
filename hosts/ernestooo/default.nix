{ ... }:
{
  imports = [
    ./hardware-configuration.nix   # copy from /etc/nixos (see README.md)

    ../../modules/base.nix
    ../../modules/users.nix
    ../../modules/audio.nix
    ../../modules/desktop-plasma.nix
    ../../modules/desktop-hyprland.nix
    ../../modules/nvidia.nix
    ../../modules/gaming.nix
    ../../modules/dev.nix
    ../../modules/windows-drives.nix
  ];

  networking.hostName = "ernestooo";

  # The NixOS version you first installed. Never change this value.
  system.stateVersion = "26.11";
}
