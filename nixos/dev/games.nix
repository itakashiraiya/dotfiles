{
  pkgs,
  unstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    (prismlauncher.override {
      jdks = [unstable.jdk25];
    })
    # disbled bc of some security issues
    # unstable.stremio
    # stremio-linux-shell
    # unstable.stermio-linux-shell

    # heroic
  ];
}
