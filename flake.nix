{
  description = "NixOS System Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      nixos-hardware,
      claude-code,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ claude-code.overlays.default ];
      };
    in
    {
      nixosConfigurations.nyx = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { 
          inherit inputs;
          pkgs-unstable = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        };
        modules = [ ./hosts/nyx/configuration.nix ];
      };

      nixosConfigurations.hermes = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { 
          inherit inputs;
          pkgs-unstable = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        };
        modules = [ ./hosts/hermes/configuration.nix
	            nixos-hardware.nixosModules.microsoft-surface-pro-9
		  ];
      };

      homeConfigurations."mimikyu@nyx" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit inputs;
          pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
        };
        modules = [ ./hosts/nyx/home.nix ];
      };

      homeConfigurations."mimikyu@hermes" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit inputs;
          pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
        };
        modules = [ ./hosts/hermes/home.nix ];
      };

      homeConfigurations."max@hermes" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit inputs;
          pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
        };
        modules = [./hosts/hermes/max.nix];
      };

      formatter.${system} = pkgs.nixfmt-tree;
    };
}
