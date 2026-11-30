{ config, lib, ... }:
{
  programs.git.signing = {
    format = "ssh";
    signByDefault = true;
    key = "${config.home.homeDirectory}/.ssh/id_ed25519_github";
    allowedSigners = ''
      ${config.programs.git.settings.user.email} namespaces="git" ${lib.trim (builtins.readFile ../ssh/keys/id_ed25519_github.pub)}
    '';
  };
}
