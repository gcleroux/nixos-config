{
  config,
  inventory,
  osConfig,
  ...
}:
let
  secret = path: config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets."ssh/${path}".path;
in
{
  home.file = {
    ".ssh/id_ed25519_github".source = secret "id_ed25519_github";
    ".ssh/id_ed25519_github.pub".source = ./keys/id_ed25519_github.pub;
    ".ssh/pinax/config".source = secret "pinax/config";
    ".ssh/pinax/id_ed25519_pinax".source = secret "pinax/id_ed25519_pinax";
    ".ssh/pinax/id_ed25519_pinax.pub".source = ./pinax/id_ed25519_pinax.pub;
    ".ssh/pinax/k0s_ed25519".source = secret "pinax/k0s_ed25519";
    ".ssh/pinax/k0s_ed25519.pub".source = ./pinax/k0s_ed25519.pub;
  };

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

    includes = [ "~/.ssh/pinax/config" ];
  };
}
