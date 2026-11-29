{
  # Fixed, so files (NFS, backups) keep their owner across hosts
  uid = 1000;
  sshKeys = [
    # The main YubiKey and its backup; they also let deploy-rs reach howl by ssh to localhost
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIF1yl0rEPhzA1t/eiziR3anCvPbL0fzAMWH38gHFfIjHAAAABHNzaDo= guillaume@yubikey"
    "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIOXtvZO90FvYqISquJQx1QteXNiXGImNpnPM/8ZqYnucAAAABHNzaDo= guillaume@securitykey"
  ];
}
