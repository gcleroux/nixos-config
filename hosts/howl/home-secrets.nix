# Home manager secrets are decrypted from the system's host key.
# I do not carry an admin key on the host, but home-manager decryption needs to happen from the system module.
let
  programs = ../../users/guillaume/home/programs;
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
    "ssh/pinax_hosts" = {
      sopsFile = programs + /ssh/hosts/pinax;
      format = "binary";
      owner = "guillaume";
    };
  };
}
