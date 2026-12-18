# flake.nix (zshmul)
{
  description = "zshmul (zsh configuration) by shmul95";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    wrappers.url = "github:lassulus/wrappers";

    typewritten-theme = { url = "github:reobin/typewritten"; flake = false; };

    # Checks-only: home-manager evaluation harness for tests/.
    home-manager = { url = "github:nix-community/home-manager/f3a30376bb9eb2f6f61816be7d6ed954b6d2a3b9"; inputs.nixpkgs.follows = "nixpkgs"; };
  };

  outputs = { self, nixpkgs, flake-utils, wrappers, typewritten-theme, home-manager }: 
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = nixpkgs.legacyPackages.${system};
      in { packages.default = import ./packages.nix { inherit pkgs wrappers typewritten-theme; };
        checks.no-tshmux = import ./tests/no-tshmux.nix { inherit pkgs self home-manager; };
      }
    )
    # maybe it will disapear in the futur cause its better to have a full on pkgs rather than a
    # home manager module but the config is much prettier than the ./packages.nix one
    // { homeManagerModules.default = import ./home-manager.nix { inherit typewritten-theme wrappers; }; };
}
