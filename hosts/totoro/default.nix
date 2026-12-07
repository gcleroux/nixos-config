{ pkgs, ... }:
{
  imports = [
    ./hardware.nix
    ./disks.nix
    ./interfaces.nix

    ./services
  ];

  host.users.guillaume.admin = true;
  host.services.node-exporter.enable = true;
  host.services.root-deploy.enable = true;

  environment.systemPackages = [ pkgs.gptfdisk ];

  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = [
      "/"
      "/srv/Movies"
      "/srv/Photos"
      "/home/games/.local/share/Steam"
    ];
  };
  services.smartd.enable = true;
  services.prometheus.exporters.smartctl = {
    enable = true;
    # calcifer's firewall and VictoriaMetrics' scrape config use this port
    port = 9101;
  };

  system.stateVersion = "25.11";
}
