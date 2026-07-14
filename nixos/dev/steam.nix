{
  # config,
  # lib,
  ...
}: {
  nixpkgs.config.allowUnfree = true; # Required for Steam

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Opens ports for remote play
    dedicatedServer.openFirewall = true; # Opens ports for dedicated servers
  };
}
