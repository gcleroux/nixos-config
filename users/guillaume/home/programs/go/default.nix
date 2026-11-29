{ config, pkgs, ... }:
{
  home.sessionPath = [ "$HOME/go/bin" ];

  home.packages = [ pkgs.gnumake ];

  programs.go = {
    enable = true;
    env = {
      # With the other caches, which backups skip
      GOMODCACHE = "${config.xdg.cacheHome}/go-mod";
      GOPRIVATE = [ "github.com/pinax-network/*" ];
    };
  };
}
