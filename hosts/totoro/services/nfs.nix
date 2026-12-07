{ lib, inventory, ... }:
let
  inherit (inventory.cidrs) lan4 lan6 cluster4;
  inherit (inventory.vpnPeers) howl;

  # Each share is the btrfs subvolume @<name> of a pool, mounted in /srv and bind-mounted into /export
  shares = {
    Movies = "717530ad-efae-402a-a397-cae119b2b1d4";
    Photos = "72a49657-790e-42e4-920d-e1cee47fd625";
    Shows = "717530ad-efae-402a-a397-cae119b2b1d4";
  };
in
{
  fileSystems = lib.concatMapAttrs (name: uuid: {
    "/srv/${name}" = {
      device = "/dev/disk/by-uuid/${uuid}";
      fsType = "btrfs";
      options = [
        "nofail"
        "noatime"
        "nosuid"
        "nodev"
        "noexec"
        "compress=zstd"
        "subvol=@${lib.toLower name}"
      ];
    };
    "/export/${name}" = {
      device = "/srv/${name}";
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
    };
  }) shares;

  # Otherwise a share that didn't mount is served from the empty folder on the root disk
  systemd.services.nfs-server.unitConfig.RequiresMountsFor = map (name: "/export/${name}") (
    lib.attrNames shares
  );

  services.nfs.server.enable = true;
  # Photos is Immich's library, so only the cluster mounts it. The root export has no crossmnt,
  # which would hand Photos to the LAN anyway; Movies and Shows are reachable through their nohide.
  services.nfs.server.exports =
    let
      # Allowed NFS clients
      trusted =
        opts:
        lib.concatMapStringsSep " " (client: "${client}(${opts})") [
          lan4
          lan6
          howl.ipv4
          howl.ipv6
        ];
      # The Kubernetes nodes on VLAN 30
      cluster = opts: "${cluster4}(${opts})";
    in
    ''
      /export            ${trusted "rw,nohide,insecure,no_subtree_check,fsid=0"} ${cluster "ro,no_subtree_check,fsid=0"}
      /export/Movies     ${trusted "rw,nohide,insecure,no_subtree_check"} ${cluster "ro,nohide,no_subtree_check"}
      /export/Photos     ${cluster "rw,nohide,no_subtree_check"}
      /export/Shows      ${trusted "rw,nohide,insecure,no_subtree_check"} ${cluster "ro,nohide,no_subtree_check"}
    '';
}
