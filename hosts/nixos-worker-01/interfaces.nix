{
  lib,
  hostname,
  inventory,
  ...
}:
let
  addr = inventory.hosts.${hostname};
  router = inventory.hosts.calcifer.cluster4;
  router6 = inventory.hosts.calcifer.cluster6;
in
{
  networking = {
    useNetworkd = true;
    useDHCP = false;

    # A plain resolv.conf, without systemd-resolved's 127.0.0.53 stub that pods can't reach
    nameservers = [ router ];
    search = [ "lan" ];

    hosts = lib.mkForce { };
    extraHosts = "${addr.cluster4} ${hostname}";

    # No host firewall: Cilium filters pod traffic and calcifer guards the cluster VLAN
    firewall.enable = false;
  };

  services.resolved.enable = false;
  systemd.network = {
    # Cilium installs its own routes and routing rules
    config.networkConfig = {
      ManageForeignRoutes = false;
      ManageForeignRoutingPolicyRules = false;
    };

    # Any physical Ethernet adapter, so the USB one can be swapped. Only connect one at a time:
    # each would get these same addresses. Kind leaves out Cilium's veths, which are also "ether".
    networks."30-lan" = {
      matchConfig = {
        Type = "ether";
        Kind = "!*";
      };
      address = [
        "${addr.cluster4}/24"
        "${addr.cluster6}/64"
      ];
      gateway = [
        router
        router6
      ];
      networkConfig.IPv6AcceptRA = false;
      linkConfig.RequiredForOnline = "routable";
    };
  };
}
