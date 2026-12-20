# Shell for bootstrapping flake-enabled nix and other tooling
{
  pkgs ?
    # If pkgs is not defined, instantiate nixpkgs from locked commit
    let
      lock = (builtins.fromJSON (builtins.readFile ./flake.lock)).nodes.nixpkgs.locked;
      nixpkgs = fetchTarball {
        url = "https://github.com/nixos/nixpkgs/archive/${lock.rev}.tar.gz";
        sha256 = lock.narHash;
      };
    in
    import nixpkgs { overlays = [ ]; },
  ...
}:
let
  # deploy-rs has no flake setting for --keep-result, and refuses a flag given twice
  deploy = pkgs.writeShellApplication {
    name = "deploy";
    text = ''
      args=()
      while (($#)); do
        case $1 in
          -k | --keep-result) ;;
          --)
            args+=("$@")
            break
            ;;
          *) args+=("$1") ;;
        esac
        shift
      done
      exec ${pkgs.deploy-rs}/bin/deploy --keep-result "''${args[@]}"
    '';
  };
in
{
  default = pkgs.mkShell {
    NIX_CONFIG = "extra-experimental-features = nix-command flakes";

    nativeBuildInputs = [
      deploy
    ]
    ++ builtins.attrValues {
      inherit (pkgs)
        age
        git
        nix
        sops
        ssh-to-age
        ;
    };
  };
}
