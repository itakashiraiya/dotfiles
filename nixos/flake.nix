{
  description = "Flake wrapper for my current NixOS system";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05"; # pick whatever you want
    nixpkgsUnstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    pkgsByLinks.url = "path:./linkpkgs";
  };

  outputs = {
    self,
    nixpkgs,
    system,
    ...
  }: {
    nixosConfigurations."my-hostname" = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
      ];
      specialArgs = {
        package = builtins.pipe self.inputs [
          (builtins.removeAttrs ["nixpkgs"])
          (builtins.map (pkg: {
            name = pkg;
            value = import pkg {inherit system;};
          }))
          builtins.listToAttrs
        ];
      }; # makes `self` available in overlays if needed
    };
  };
}
