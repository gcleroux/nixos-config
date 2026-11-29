{ ... }:
{
  imports = [
    ./programs/bash
    ./programs/bat
    ./programs/bottom
    ./programs/cli-tools
    ./programs/eza
    ./programs/fish
    ./programs/fzf
    ./programs/git
    ./programs/network-tools
    ./programs/ripgrep
    ./programs/starship
    ./programs/zoxide
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    MANPAGER = "nvim +Man!";
  };
}
