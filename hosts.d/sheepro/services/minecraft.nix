{
  flake,
  ...
}:

{
  imports = [
    flake.inputs.nix-minecraft.nixosModules.minecraft-servers
  ];

  nixpkgs.overlays = [ flake.inputs.nix-minecraft.overlay ];
  nixpkgs.superConfig.allowUnfreeList = [
    "neoforge"
    "minecraft-server"
  ];

  services.minecraft-servers = {
    enable = true;
    eula = true;
    dataDir = "/var/lib/minecraft";
  };
}
