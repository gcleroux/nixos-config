{
  disko.devices = {
    disk = {
      nvme = {
        type = "disk";
        device = "/dev/disk/by-id/nvme-Samsung_SSD_980_1TB_S64ANS0W311686Z";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              priority = 1;
              name = "ESP";
              start = "1M";
              end = "1024M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                # The top level, where btrbk snapshots the subvolumes
                mountpoint = "/mnt/btr_pool";
                mountOptions = [
                  "nofail"
                  "compress=zstd"
                  "noatime"
                  "subvolid=5"
                ];
                subvolumes = {
                  "@" = {
                    mountpoint = "/";
                    mountOptions = [ "compress=zstd" ];
                  };
                  "@home" = {
                    mountOptions = [ "compress=zstd" ];
                    mountpoint = "/home";
                  };
                  "@nix" = {
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/nix";
                  };
                  "@var" = {
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/var";
                  };
                  "@snapshots" = {
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/.snapshots";
                  };
                  # Volumes of k3s's local-path provisioner, and k3s's own state (SQLite
                  # datastore, token, certificates): both backed up by btrbk
                  "@appdata" = {
                    mountOptions = [
                      "nofail"
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/var/lib/appdata";
                  };
                  "@k3s-server" = {
                    mountOptions = [
                      "nofail"
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/var/lib/rancher/k3s/server";
                  };
                  # qBittorrent's unfinished downloads: their scattered small writes are fast here
                  # and crawl over NFS to totoro's hard drives. Not in btrbk, whose snapshots would
                  # keep every partial file. disko only creates subvolumes when formatting, so on
                  # the running system: `btrfs subvolume create /mnt/btr_pool/@downloads` before
                  # deploying, then `install -d -o 1000 -g 100 -m 2775 /var/lib/downloads/qbittorrent`
                  # and `chattr +C` on it (no copy-on-write for files rewritten piece by piece)
                  "@downloads" = {
                    mountOptions = [
                      "nofail"
                      "compress=zstd"
                      "noatime"
                    ];
                    mountpoint = "/var/lib/downloads";
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
