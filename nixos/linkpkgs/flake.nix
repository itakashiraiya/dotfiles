{
  description = "Creates a group of pkgs by their links!";

  inputs = {
    nvim.url = "github:Neovim/nvim";
    zig.url = "github:Ziggers/zig";

    nixpkgs-stable.url = "github:NixOs/nixpkgs/nixos-23.11";
    nixpkgs-unstable.url = "github:NixOs/nixpkgs/nixos-unstable";
  };

  outputs = {inputs}: let
    pipe = v: fs: builtins.foldl' (acc: f: f acc) v fs;
    mkHandle = name: ./. + "/${name}.nix";
    override = names: ch:
      builtins.map (name:
        pipe name [
          mkHandle
        ])
      names;
    stable-overrides = [];
    unstable-overrides = [];
    custom = pipe inputs [
      (builtins.removeAttrs ["self"])
      # (builtins.mapAttrs a)
    ];
    stable-pkgs = override stable-overrides inputs.nixpkgs-stable;
    unstable-pkgs = override unstable-overrides inputs.nixpkgs-unstable;
  in {
    packages = custom // stable-pkgs // unstable-pkgs;
  };
}
