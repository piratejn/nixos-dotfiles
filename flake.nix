{
    description = "Nix";
    inputs = {
        nixpkgs.url = "nixpkgs/nixos-26.05";
        nixpkgs-unstable.url = "nixpkgs/nixos-unstable";
        home-manager = {
            url = "github:nix-community/home-manager/release-26.05";
            inputs.nixpkgs.follows = "nixpkgs";
        };

        chaotic = {
            url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
        };

        noctalia = {
            url = "github:noctalia-dev/noctalia";
            # inputs.nixpkgs.follows = "nixpkgs";
        };

        nixpkgs-mesa.url = "github:NixOS/nixpkgs/e40d29d4282c0524cfc54fd7942c797e58c1339e";
    };

    outputs = inputs@{ self, nixpkgs, home-manager, chaotic, nixpkgs-mesa, nixpkgs-unstable, ... }: 
    let
        system = "x86_64-linux";
        pkgsUnstable = import nixpkgs { inherit system; };
        pkgsMhw = import nixpkgs-mesa { inherit system; };
    in {
        packages.${system} = {
            mesa = pkgsMhw.mesa;
            mesa-doom = pkgsUnstable.mesa;
        };
        nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
            specialArgs = { inherit inputs; inherit nixpkgs-mesa; };
            modules = [
                chaotic.nixosModules.default
                ./configuration.nix
                home-manager.nixosModules.home-manager {
                    home-manager = {
                        useGlobalPkgs = true;
                        useUserPackages = true;
                        users.jackson = import ./home.nix;
                        backupFileExtension = "backup";
                    };
                }

                ./noctalia.nix
            ];
        };
    };

    nixConfig = {
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };
}
