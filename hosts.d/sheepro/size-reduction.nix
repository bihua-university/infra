{
  imports = [
    # disable since etc-overlay enabled by it will break lxc
    # (modulesPath + "/profiles/perlless.nix")
  ];

  fonts.fontconfig.enable = false;

  boot.bcache.enable = false;

  programs.nano.enable = false;

  nixpkgs.overlays = [
    (final: _prev: {
      nix-info = final.bash;
    })
  ];
}
