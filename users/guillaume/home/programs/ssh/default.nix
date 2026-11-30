{
  config,
  inventory,
  lib,
  osConfig,
  ...
}:
{
  home.file = lib.mergeAttrsList (
    map
      (key: {
        ".ssh/${key}".source = config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets."ssh/${key}".path;
        ".ssh/${key}.pub".source = ./keys + "/${key}.pub";
      })
      [
        "id_ed25519_github"
        "id_ed25519_pinax"
      ]
  );

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."*".ForwardAgent = false;

    # Every YubiKey login costs a touch, and a deploy opens several connections
    settings."calcifer totoro nixos-worker-01 localhost" = {
      IdentityFile = [
        "~/.ssh/id_ed25519_sk"
        "~/.ssh/id_ed25519_sk_backup"
      ];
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
