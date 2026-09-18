{pkgs}:
pkgs.stdenv.mkDerivation {
  pname = "zig-latest";
  version = "unstable";

  src = builtins.fetchTarball {
    url = "https://github.com/ziglang/zig/archive/master.tar.gz";
    sha256 = null; # Nix will compute hash automatically
  };

  nativeBuildInputs = with pkgs;
    [
      cmake
    ]
    ++ (with llvmPackages_15; [
      llvm
      lld
      libclang
    ]);

  buildInputs = [];

  doCheck = false;

  preBuild = ''
    export HOME=$TMPDIR
  '';
}
