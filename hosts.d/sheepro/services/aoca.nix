{
  lib,
  pkgs,
  config,
  ...
}:

let
  cfg = config.services.minecraft-servers.servers.aoca;
  pack = pkgs.all-of-create-aeronautics;
  icon = "${pack}/server-icon.png";
in
{
  services.minecraft-servers.servers.aoca = {
    enable = true;
    openFirewall = true;
    package = pkgs.neoforgeServers.neoforge-1_21_1-21_1_267;
    enableReload = true;
    extraReload = ''
      say reloading...
    '';
    jvmOpts = "-Xms8G -Xmx8G";
    serverProperties = {
      difficulty = 1;
      spawn-protection = 1;
      server-port = 15409;
      online-mode = false;
      motd = "All of Create: Aeronautics powered by BHU & made with love";
      max-tick-time = 60 * 1000; # 1 minute
      allow-flight = true;
    };
    files = {
      config = "${pack}/config";
      defaultconfigs = "${pack}/defaultconfigs";
      datapacks = "${pack}/datapacks";
      schematics = "${pack}/schematics";
    };
    symlinks = {
      mods = "${pack}/mods";
      "server-icon.png" = icon;
    };
  };

  topology.self = lib.mkIf cfg.enable {
    services.minecraft = {
      name = "Minecraft";
      info = "mc.estin.space";
      inherit icon;
    };
  };
}
