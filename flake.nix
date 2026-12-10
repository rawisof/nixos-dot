{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix.url = "github:nix-community/stylix";
  };
  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    stylix,
    mango,
    noctalia,
    ...
  }: {
    nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
      modules = [
        home-manager.nixosModules.home-manager
        ./configuration.nix
        mango.nixosModules.mango
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.joke = import ./home.nix;
          home-manager.sharedModules = [
            stylix.homeModules.stylix
          ];
        }
      ];
    };
  };
}
