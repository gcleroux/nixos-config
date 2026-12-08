# totoro storage

The NVMe (system) is declared in `disks.nix`. The pools below were set up by
hand and are only mounted, by UUID, in `services/nfs.nix`,
`services/photos.nix`, `services/backups/default.nix` and
`services/game-streaming/default.nix`.
Keep them out of disko: a reinstall with nixos-anywhere formats every disk
disko declares.

## Layout

Each hard drive holds one LVM volume group named after it, with two volumes,
`safe` and `media`. The btrfs pools span those volumes.

| Drive                 | Serial   | VG     | `safe`  | `media` |
|-----------------------|----------|--------|---------|---------|
| Seagate IronWolf 4 TB | ZDHAL4NL | `hdd1` | 1.4 TiB | rest    |
| Seagate IronWolf 4 TB | ZDHALY0X | `hdd2` | 1.4 TiB | rest    |
| WD Black 4 TB         | VBG168WR | `hdd3` | 1.4 TiB | rest    |

| Pool  | UUID       | Devices                       | Data / metadata | Subvolumes                                                |
|-------|------------|-------------------------------|-----------------|-----------------------------------------------------------|
| safe  | `72a49657` | `hdd{1,2,3}/safe`             | raid1 / raid1   | `@photos` → `/srv/Photos`, `@backups` → `/srv/Backups`, `@snapshots` (top level at `/mnt/safe`) |
| media | `717530ad` | `hdd{1,2,3}/media`            | single / raid1  | `@media` → `/srv/Media` (`movies/`, `shows/`, `torrents/`)  |
| games | `27cf16d7` | Samsung 860 EVO + Crucial BX500, no LVM | raid0 / raid1 | `@games` → `/home/games/.local/share/Steam` (top level at `/mnt/games`) |

`safe` is for anything that can't be lost: every file is on two of the three
drives. `media` and `games` keep one copy, since they can be re-downloaded.

`@media` holds the libraries and the torrents together because Sonarr and
Radarr hardlink a finished download into `movies/` or `shows/` while it keeps
seeding. A hardlink can't cross subvolumes; across them every import would be a
full copy.

## Rules

- One VG per drive. btrfs puts the two copies of a file on two different
  devices, and with one VG per drive those are always two different drives.
- Only btrfs mirrors, never LVM raid or mdadm. btrfs can repair a corrupted
  copy from the good one only when it holds both copies itself.
- No LVM snapshots of these volumes (a snapshot has the same btrfs UUID and
  can corrupt the pool), and no thin volumes. Use btrfs snapshots.

## Give safe more space

Move space from `media` to `safe` on each drive. 300G per drive adds about
450G to `safe`. `-r` makes LVM resize the matching btrfs device too, online.

```sh
for n in 1 2 3; do
  lvreduce -r -L -300G hdd$n/media
  lvextend -r -L +300G hdd$n/safe
done
```

## Get back a deleted photo

`@photos` is Immich's library (originals in `library/`, and Immich's own
database dumps in `backups/`). Look in Immich's trash first: it keeps deleted
photos for 30 days.

btrbk snapshots `@photos` every hour it changed, read-only, into
`/mnt/safe/@snapshots`. It keeps them all for 2 days, then one a day for 14
days, one a week for 8 weeks and one a month for 12 months. A deleted photo
keeps using space until the last snapshot holding it is gone.

```sh
ls /mnt/safe/@snapshots    # photos.<date>, oldest first
cp -a /mnt/safe/@snapshots/photos.<date>/library/<path> /tmp/
```

Then upload the copy through Immich. A file put back into `library/` by hand
doesn't reappear: Immich only knows the photos in its database.

## When a hard drive dies

Every hard drive holds part of both pools, so neither one mounts by itself and
the NFS server stays off (it needs every share). Boot and SSH work normally.

1. New drive: one partition, a VG with the dead drive's name, the same `safe`
   size as the other drives (`lvs`).
   ```sh
   sgdisk -n1:0:0 -t1:8e00 /dev/disk/by-id/<new>
   vgcreate hdd<N> /dev/disk/by-id/<new>-part1
   lvcreate -L <safe size> -n safe hdd<N>
   lvcreate -l 100%FREE -n media hdd<N>
   ```
2. `safe` has everything. Mount it degraded from a surviving drive and copy
   the missing half onto the new volume:
   ```sh
   mount -o degraded,subvol=@photos /dev/hdd<surviving>/safe /srv/Photos
   btrfs filesystem show /srv/Photos    # devid of the missing device
   btrfs replace start -B <missing devid> /dev/hdd<N>/safe /srv/Photos
   umount /srv/Photos
   udevadm trigger --settle /dev/mapper/hdd*-safe   # or systemd keeps waiting for it
   systemctl start srv-Photos.mount srv-Backups.mount mnt-safe.mount
   ```
3. `media` lost that drive's files and only mounts read-only, so it can't be
   repaired. To save what's left, `mount -o degraded,ro /dev/hdd<surviving>/media /mnt`
   and copy it out. Then recreate it with its old UUID, so the config doesn't
   change, and re-download:
   ```sh
   btrfs device scan --forget
   wipefs -a /dev/hdd1/media /dev/hdd2/media /dev/hdd3/media
   mkfs.btrfs -U 717530ad-efae-402a-a397-cae119b2b1d4 -L media -d single -m raid1 /dev/hdd1/media /dev/hdd2/media /dev/hdd3/media
   mount /dev/hdd1/media /mnt && btrfs subvolume create /mnt/@media
   mkdir -p /mnt/@media/{movies,shows,torrents/movies,torrents/shows}
   chown -R root:users /mnt/@media && chmod -R 2775 /mnt/@media && umount /mnt
   systemctl start srv-Media.mount nfs-server
   ```

## When an SSD dies

The games pool is lost and Steam won't start until it's back. Recreate it on
the new pair with its old UUID, then log in to Steam again and re-download:

```sh
wipefs -a /dev/disk/by-id/<ssd1> /dev/disk/by-id/<ssd2>
mkfs.btrfs -U 27cf16d7-cbfa-41da-bf16-ec42bd479584 -L games -d raid0 -m raid1 /dev/disk/by-id/<ssd1> /dev/disk/by-id/<ssd2>
mount /dev/disk/by-id/<ssd1> /mnt && btrfs subvolume create /mnt/@games && chown games:users /mnt/@games && umount /mnt
systemctl start home-games-.local-share-Steam.mount mnt-games.mount greetd
```

## Alerts

VictoriaMetrics emails an alert (rules in flux-infra,
`infra/monitoring/configs/hosts/totoro/rules.yaml`) when:

- SMART says a drive is failing, or its bad sector, cable (CRC) or NVMe
  media error counts went up in the last day
- a drive disappears
- btrfs counted read, write, flush, corruption or generation errors on a
  device
- a pool isn't mounted, or a scrub or the Photos snapshots failed

btrfs keeps its error counts across reboots, so that alert stays on until
they're reset. Once the cause is dealt with (a scrub, a cable, a new drive):

```sh
btrfs device stats /srv/Photos      # or /srv/Media, /mnt/games, /
btrfs device stats -z /srv/Photos
```
