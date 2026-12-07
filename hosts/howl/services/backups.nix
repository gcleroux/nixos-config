{ config, ... }:
{
  # Hourly snapshots of /home, pulled by totoro whenever howl is awake on the dock
  host.services.btrbk-source = {
    enable = true;
    subvolumes."@home" = "home";
  };

  systemd.tmpfiles.rules = [
    # A subvolume of its own, so snapshots of /home skip the caches. Backups don't hold it,
    # so this recreates it after a reinstall or a restore.
    "v ${config.users.users.guillaume.home}/.cache 0755 guillaume users -"
  ];
}
