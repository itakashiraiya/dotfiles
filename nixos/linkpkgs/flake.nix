{
  description = "Creates a group of pkgs by their links!";

  inputs.my = {
    nvim.url = "github:Neovim/nvim";
    zig.url = "github:Ziggers/zig";
  };

  outputs = {
    self,
    system,
  }: {
    packages = builtins.map (pkg: import pkg {inherit system;}) (builtins.attrNames self.inputs.my);
  };
}
# )
# )
# )

