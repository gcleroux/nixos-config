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

  # The Pinax repos' key (age1w25xrw…), kept locked to the YubiKey and the admin key
  home.sessionVariables.SOPS_AGE_KEY_CMD = "${pkgs.age}/bin/age -d -i ${ageDir}/yubikey.txt ${ageDir}/work.age";
}
