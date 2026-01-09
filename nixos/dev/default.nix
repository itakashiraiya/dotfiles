# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL
{
  config,
  lib,
  pkgs,
  ...
}: let
  unstable = import (builtins.fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz";
  }) {system = pkgs.system;};
  mapChosen = packages: builtins.concatLists (map (lang: packages.${lang} or []) chosen_languages);
  chosen_languages = [
    "nix"
    "c"
    "lua"
    "rust"
    "ocaml"
    "java"
    "kotlin"
    "zig"
  ];
  nvim-tools = with pkgs; {
    nix = [nil alejandra];
    c = [clang clang-tools];
    lua = [lua-language-server stylua];
    rust = [rustup];
    ocaml = [ocamlPackages.ocaml-lsp ocamlformat];
    java = [jdt-language-server];
    kotlin = [kotlin-language-server];
  };
  language-tools = with pkgs; {
    c = [clang];
    ocaml = [opam gnumake];
    rust = [rustup];
    lua = [lua54Packages.lua lua54Packages.luarocks gcc];
    java = [jdk gradle];
    kotlin = [jdk gradle];
  };
  tools = with pkgs; [
    git
    tmux
    zip
    ranger
    fzf
    jq
    zsh
  ];
in {
  # users.defaultUserShell = pkgs.zsh;
  # users.extraUsers."nixos" = {
  #   shell = pkgs.zsh;
  # };

  # programs.zsh.enable = true;
  environment.variables.EDITOR = "nvim";
  environment.variables.VISUAL = "nvim";
  environment.systemPackages = let
    neovim-wrapped = unstable.neovim-unwrapped.overrideAttrs (oldAttrs: {
      # Add makeWrapper to the build-time dependencies.
      nativeBuildInputs = (oldAttrs.nativeBuildInputs or []) ++ [pkgs.makeWrapper];
      # Define the wrapping logic in a new postFixup phase.
      postFixup =
        oldAttrs.postFixup or ""
        + ''
          wrapProgram "$out/bin/nvim" \
            --prefix PATH : "${pkgs.lib.makeBinPath (mapChosen nvim-tools)}"
        '';
    });
  in
    tools ++ mapChosen language-tools ++ [neovim-wrapped];
}
