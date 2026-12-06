# Home manager secrets are decrypted from the system's host key.
# I do not carry an admin key on the host, but home-manager decryption needs to happen from the system module.
let
  programs = ../../users/guillaume/home/programs;
  sshFile = path: {
    sopsFile = programs + "/ssh/${path}";
    format = "binary";
    owner = "guillaume";
  };
in
{
  sops.secrets = {
    "aerc/migadu_password" = {
      sopsFile = programs + /aerc/secrets.yaml;
      owner = "guillaume";
    };
    "aerc/gmail_password" = {
      sopsFile = programs + /aerc/secrets.yaml;
      owner = "guillaume";
    };
    "ssh/id_ed25519_github" = sshFile "keys/id_ed25519_github";
    "ssh/pinax/config" = sshFile "pinax/config";
    "ssh/pinax/id_ed25519_pinax" = sshFile "pinax/id_ed25519_pinax";
    "ssh/pinax/k0s_ed25519" = sshFile "pinax/k0s_ed25519";
  };
}
