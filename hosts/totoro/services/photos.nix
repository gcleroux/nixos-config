{
  # The safe pool's top level, where btrbk keeps @photos' snapshots in @snapshots
  fileSystems."/mnt/safe" = {
    device = "/dev/disk/by-uuid/72a49657-790e-42e4-920d-e1cee47fd625";
    fsType = "btrfs";
    options = [
      "nofail"
      "noatime"
      "nosuid"
      "nodev"
      "noexec"
      "compress=zstd"
      "subvolid=5"
    ];
  };

  # The share is writable over NFS, and the mirror doesn't bring back a deleted photo
  services.btrbk.instances.photos = {
    onCalendar = "hourly";
    settings = {
      timestamp_format = "long-iso";
      snapshot_create = "onchange";
      snapshot_preserve_min = "2d";
      snapshot_preserve = "14d 8w 12m";
      volume."/mnt/safe" = {
        snapshot_dir = "@snapshots";
        subvolume."@photos".snapshot_name = "photos";
      };
    };
  };
  systemd.services.btrbk-photos.unitConfig.RequiresMountsFor = [ "/mnt/safe" ];
}
