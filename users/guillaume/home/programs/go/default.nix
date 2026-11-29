{ config, pkgs, ... }:
{
  home.sessionPath = [ "${config.xdg.dataHome}/go/bin" ];

  home.packages = [ pkgs.gnumake ];

  programs.go = {
    enable = true;
    env = {
      # Out of ~, instead of the default ~/go
      GOPATH = "${config.xdg.dataHome}/go";
      # With the other caches, which backups skip
      GOMODCACHE = "${config.xdg.cacheHome}/go-mod";
      GOPRIVATE = [ "github.com/pinax-network/*" ];
    };
  };
}
