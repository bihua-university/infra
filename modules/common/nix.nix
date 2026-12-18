{
  pkgs,
  lib,
  ...
}:

let
  inherit (pkgs.stdenv) isDarwin;
in
{
  system.disableInstallerTools = true;

  # Disable nixpkgs pinning to reduce closure size
  nixpkgs.flake = {
    setNixPath = false;
    setFlakeRegistry = false;
  };
  nix = {
    channel.enable = false;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        # "https://mirrors.cernet.edu.cn/nix-channels/store"
        "https://mirrors.ustc.edu.cn/nix-channels/store/"
        # down: Fri Feb 14 12:47:20 AM CST 2025
        # "https://mirror.sjtu.edu.cn/nix-channels/store"
      ];
      use-xdg-base-directories = true;
      trusted-public-keys = [
        "dorothy-store:Q3z08JESCFxgu3HdOhze+Gp+uwo+JiqfJHCpmzT6Zgc="
      ];
      builders-use-substitutes = true;
      trusted-users = [
        "root"
        "jinser"
        "@wheel"
        "@admin"
      ];
      download-buffer-size = 67108864 * 2; # 64 mebibytes (default) * 2
    };

    gc = {
      automatic = lib.mkDefault true;
      options = "--delete-older-than 21d";
    }
    // (
      if isDarwin then
        {
          interval = {
            Weekday = 0;
            Hour = 5;
            Minute = 30;
          };
        }
      else
        {
          dates = "Mon *-*-* 00:05:30";
        }
    );
    optimise = {
      automatic = true;
      # after GC 10 minutes
      dates = [ "Mon *-*-* 00:05:40" ];
    };
  };
}
