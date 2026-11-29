{ pkgs, ... }:
{
  services.pcscd.enable = true;

  environment.systemPackages = [ pkgs.yubikey-manager ];
  programs.yubikey-touch-detector.enable = true;
}
