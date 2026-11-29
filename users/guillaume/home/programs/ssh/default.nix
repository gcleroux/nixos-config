{ inventory, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*" = {
      # Never forward the agent, unless a host in the includes (read first) asks for it
      ForwardAgent = false;
      # Tried after any key the host's own block names, such as the Pinax hosts' key
      IdentityFile = [
        "~/.ssh/id_ed25519_sk"
        "~/.ssh/id_ed25519_sk_backup"
      ];
    };

    # Every YubiKey login costs a touch, and a deploy or a Go fetch opens several connections
    settings."calcifer totoro nixos-worker-01 localhost github.com" = {
      ControlMaster = "auto";
      ControlPath = "/run/user/%i/ssh-%C";
      ControlPersist = "10m";
    };

    # By IP, since calcifer serves the DNS and that may be what's broken
    settings.calcifer.HostName = inventory.hosts.calcifer.lan4;

    includes = [ "hosts/pinax" ];
  };

  sops.secrets.pinax_ssh_hosts = {
    sopsFile = ./hosts/pinax;
    path = ".ssh/hosts/pinax";
    mode = "0400";
    format = "binary";
  };
}
