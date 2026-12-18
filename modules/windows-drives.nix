{ ... }:
let
  # In-kernel ntfs3 driver. Files are owned by the main user (uid 1000,
  # group "users"). nofail + a short timeout means a missing or "dirty"
  # drive (e.g. Windows Fast Startup left it hibernated) never blocks boot.
  ntfsOptions = [
    "uid=1000"
    "gid=100"
    "umask=0022"
    "windows_names"   # refuse filenames Windows can't handle
    "nofail"
    "x-systemd.device-timeout=5s"
  ];
in
{
  boot.supportedFilesystems = [ "ntfs" ];

  # C: drive. Read-only so Linux can't damage the Windows install;
  # change "ro" to "rw" if you really need to write to it.
  fileSystems."/mnt/windows" = {
    device = "/dev/disk/by-uuid/860AB8540AB842CB";
    fsType = "ntfs3";
    noCheck = true;   # no Linux fsck for NTFS; use chkdsk from Windows
    options = ntfsOptions ++ [ "ro" ];
  };

  # "Big Files+Projects - 1TB M2"
  fileSystems."/mnt/projects" = {
    device = "/dev/disk/by-uuid/E2F0194DF0192975";
    fsType = "ntfs3";
    noCheck = true;   # no Linux fsck for NTFS; use chkdsk from Windows
    options = ntfsOptions;
  };

  # "Games - 500GB SSD"
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/78CE65BACE657174";
    fsType = "ntfs3";
    noCheck = true;   # no Linux fsck for NTFS; use chkdsk from Windows
    options = ntfsOptions;
  };
}
