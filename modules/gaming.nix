{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  # Gaming-focused sched_ext scheduler (runs on the stock kernel, can be
  # switched or stopped at runtime with `scxctl` if it misbehaves)
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  # ntsync: kernel-side NT sync primitives used by Proton/Wine
  boot.kernelModules = [ "ntsync" ];

  # Compressed swap in RAM (the system has no swap otherwise)
  zramSwap.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    protontricks
    slimevr
  ];

  # ALVR VR streaming server
  programs.alvr = {
    enable = true;
    openFirewall = true;
    package = pkgs.alvr; # optional override
  };

  services.udev.packages = [ pkgs.slimevr ]; #udev rules for SlimeVR
}
