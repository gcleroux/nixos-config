{ pkgs, ... }:
{
  programs.gpg = {
    enable = true;
    # scdaemon's own CCID driver holds the card exclusively, locking out ykman and age-plugin-yubikey
    scdaemonSettings = {
      disable-ccid = true;
      pcsc-shared = true;
    };
  };
  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 28800;
    pinentry.package = pkgs.pinentry-gnome3;
  };
}
