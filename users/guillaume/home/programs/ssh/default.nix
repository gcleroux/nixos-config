{
  config,
  inventory,
  osConfig,
  ...
}:
{
  home.file.".ssh/id_ed25519_github".source =
    config.lib.file.mkOutOfStoreSymlink
      osConfig.sops.secrets."ssh/id_ed25519_github".path;
  home.file.".ssh/id_ed25519_github.pub".source = ./keys/id_ed25519_github.pub;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*".ForwardAgent = false;

    # Tried after any key the host's own block names, such as the Pinax hosts' key.
    # Not for GitHub: ssh tries agent keys in the agent's order, which puts the YubiKey first.
    settings."* !github.com".IdentityFile = [
      "~/.ssh/id_ed25519_sk"
      "~/.ssh/id_ed25519_sk_backup"
    ];

    # Every YubiKey login costs a touch, and a deploy opens several connections
    settings."calcifer totoro nixos-worker-01 localhost" = {
      ControlMaster = "auto";
      ControlPath = "/run/user/%i/ssh-%C";
      ControlPersist = "10m";
    };

    settings."github.com" = {
      IdentityFile = "~/.ssh/id_ed25519_github";
      IdentitiesOnly = true;
    };

    # By IP, since calcifer serves the DNS and that may be what's broken
    settings.calcifer.HostName = inventory.hosts.calcifer.lan4;

    includes = [ osConfig.sops.secrets."ssh/pinax_hosts".path ];
  };
}
