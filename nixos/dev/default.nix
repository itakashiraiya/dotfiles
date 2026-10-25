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
  # unstable = import inputs.nixpkgs-unstable {system = pkgs.system;};
  myTex = pkgs.texlive.combine {inherit (pkgs.texlive) scheme-medium latexmk bibtex biber;};
  mapChosen = packages: builtins.concatLists (map (lang: packages.${lang} or []) chosen_languages);
  chosen_languages = [
    "java"
    "latex"
    "llvm"
    "lua"
    "nix"
    "ocaml"
    "zig"
    "c"
    "js"
    # "kotlin"
    # "rust"
  ];
  nvim-tools = with pkgs; {
    c = [clang clang-tools];
    java = [jdt-language-server];
    js = [typescript-language-server];
    kotlin = [kotlin-language-server];
    latex = [myTex tree-sitter nodejs];
    lua = [lua-language-server stylua];
    nix = [nil alejandra];
    ocaml = [ocamlPackages.ocaml-lsp ocamlformat];
    rust = [rustup];
    zig = [zls];
  };
  language-tools = with pkgs; {
    c = [clang];
    java = [unstable.jdk25 unstable.gradle];
    kotlin = [jdk17 gradle];
    latex = [zathura zathuraPkgs.zathura_pdf_poppler];
    llvm = [libllvm];
    lua = [lua54Packages.lua lua54Packages.luarocks gcc];
    ocaml = [opam ocaml dune_3 gnumake ocamlPackages.ppx_enumerate ocamlPackages.findlib];
    rust = [rustup];
    zig = [zig];
  };
  tools = with pkgs; [
    git
    tmux
    zip
    ranger
    fzf
    jq
    zsh
    psmisc

    parted
    exfat
    pacman

    #uni
    maven
    docker
    protobuf
    protoc-gen-grpc-java
  ];
in {
  _module.args = {
    inherit unstable;
  };
  imports = [./steam.nix ./games.nix];
  # users.defaultUserShell = pkgs.zsh;
  # users.extraUsers."nixos" = {
  #   shell = pkgs.zsh;
  # };
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
    # Optional: if you want rootless mode instead
    # rootless = { enable = true; setSocketVariable = true; };
  };

  services.openssh.enable = false;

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
