{ inventory, osConfig, ... }:
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*" = {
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

    includes = [ osConfig.sops.secrets."ssh/pinax_hosts".path ];
  };
}
