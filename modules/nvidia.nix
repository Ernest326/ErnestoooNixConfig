{ config, ... }:
{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;   # 32-bit games and Steam
  };

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;                     # open kernel modules (RTX 40-series)
    nvidiaSettings = true;
    powerManagement.enable = true;   # set false if resume from suspend misbehaves
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
}
