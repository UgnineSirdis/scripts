{
  description = "Home Manager configurations for remote hosts and workstations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, nix-vscode-extensions, ... }:
    let
      system = builtins.currentSystem;
      pkgs = nixpkgs.legacyPackages.${system};
      mkHome = profile: home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit nix-vscode-extensions; };
        modules = [ profile ];
      };
    in
    {
      homeConfigurations = {
        remote = mkHome ./profiles/remote.nix;
        nebius-remote = mkHome ./profiles/nebius-remote.nix;
        workstation = mkHome ./profiles/workstation.nix;
        nebius-workstation = mkHome ./profiles/nebius-workstation.nix;
      };
    };
}
