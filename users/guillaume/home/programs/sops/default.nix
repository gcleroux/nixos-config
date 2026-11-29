{ config, pkgs, ... }:
let
  ageDir = "${config.xdg.configHome}/sops/age";
in
{
  home.packages = with pkgs; [
    age
    age-plugin-yubikey
    sops
    ssh-to-age
  ];

  # The Pinax repos' age keys, kept locked to the YubiKey and the admin key. age comes from PATH:
  # a store path here would go stale in running sessions after an update.
  home.sessionVariables.SOPS_AGE_KEY_CMD = "age -d -i ${ageDir}/yubikey.txt ${ageDir}/work.age";
}
