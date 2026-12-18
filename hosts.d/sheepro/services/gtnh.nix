{
  lib,
  pkgs,
  config,
  flake,
  ...
}:

let
  cfg = config.services.minecraft-servers.servers.gtnh;
  inherit (flake.inputs) nix-minecraft;

  icon = pkgs.fetchurl {
    url = "https://assets.purejs.icu/icons/server-icon-GTNH-pig-front.png";
    sha256 = "sha256-lwPTkI3/yIMtdlrPvkeW01KZ+PCd4LDjFKSxmkkL8CM=";
  };
in
{
  imports = [ nix-minecraft.nixosModules.minecraft-servers ];
  nixpkgs.overlays = [ nix-minecraft.overlay ];

  # Maintenance Tools
  environment.systemPackages = lib.mkIf cfg.enable (
    with pkgs;
    [
      tmux
      unar
    ]
  );

  networking.firewall = {
    allowedTCPPorts = [ cfg.serverProperties.server-port ];
    allowedUDPPorts = [ cfg.serverProperties.server-port ];
  };

  services.minecraft-servers = {
    enable = true;
    eula = true;
    dataDir = "/var/lib/minecraft";
    servers.gtnh =
      let
        package = pkgs.gtnh.override {
          jre_headless = pkgs.graalvmPackages.graalvm-ce;
        };
      in
      {
        enable = true;
        enableReload = true;
        extraReload = ''
          say reloading...
        '';
        inherit package;
        jvmOpts = "-Xms12G -Xmx12G -Dfml.readTimeout=180";
        # whitelist = { };
        serverProperties = {
          level-type = "rwg";
          difficulty = 3;
          spawn-protection = 1;
          server-port = 15409;
          online-mode = false;
          motd = "GT:NH powered by BHU & made with love";
          max-tick-time = 60 * 1000; # 1 minute
          allow-flight = true;
        };
        files = {
          config = "${package}/lib/config";
          serverutilities = "${package}/lib/serverutilities";
          "serverutilities/serverutilities.cfg" = "${./gtnh/serverutilities.cfg}";
          "config/JourneyMapServer/world.cfg" = "${./gtnh/journeymap-world.cfg}";
          # "dynmap/configuration.txt" = {
          #   format = pkgs.formats.yaml { };
          #   value = (import ./configs/dynmap.default.nix) // {
          #     webserver-port = 8123;
          #     deftemplatesuffix = "hires";
          #     defaultmap = "surface";
          #     defaultworld = "world";
          #   };
          # };
        };
        symlinks = {
          "server-icon.png" = icon;
          # "mods/gtnh-web-map-0.4-beta-1.jar" = pkgs.fetchurl rec {
          #   pname = "gtnh-web-map";
          #   version = "0.4-beta-1";
          #   url = "https://github.com/GTNewHorizons/GTNH-Web-Map/releases/download/${version}/gtnh-web-map-${version}.jar";
          #   hash = "sha256-MfNpXlQzcGOpbOkGnzgo6tnUWDebt+R0EAv1zsaBRE0=";
          # };
          "mods/PierceSkinRestorer-1.0.6.jar" = pkgs.fetchurl rec {
            pname = "pierceskinrestorer";
            version = "1.0.6";
            url = "https://github.com/williampierce-hue/pierceskinrestorer/releases/download/v${version}/PierceSkinRestorer-${version}.jar";
            hash = "sha256-/L6B5d0Wkrr+eI6+RqgvDZiEsW294sa9CVtbAlJMRMg=";
          };
          "mods/worldedit-v0.0.10.jar" =
            "${pkgs.worldedit-gtnh}/share/java/worldedit-v0.0.10.jar";
        };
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
