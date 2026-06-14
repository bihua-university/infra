{
  flake,
  pkgs,
  lib,
  config,
  ...
}:

let
  enable = true;
  cfg = config.services.bifrost;
  inherit (flake.inputs) bifrost;

  upstream-ui = pkgs.callPackage "${bifrost}/nix/packages/bifrost-ui.nix" {
    src = bifrost;
    version = "54ec431";
  };
  bifrost-ui = upstream-ui.overrideAttrs (old: {
    npmDeps = old.npmDeps.overrideAttrs (_: {
      outputHash = "sha256-EOrr3841HA+C/DY4Usq0Vbqc7YEB793q9yIhV0N3Psc=";
    });
  });
  bifrost-http =
    (pkgs.callPackage "${bifrost}/nix/packages/bifrost-http.nix" {
      inputs.nixpkgs = bifrost.inputs.nixpkgs;
      src = bifrost;
      version = "54ec431";
      inherit bifrost-ui;
    }).overrideAttrs
      (old: {
        goModules = old.goModules.overrideAttrs (_: {
          outputHash = "sha256-A7XJmY+EdUtbdOvhKw8yHaJ6CWq7SzZF/VxgdXer6uw=";
        });
      });
in
{
  imports = [ bifrost.nixosModules.bifrost ];

  services.bifrost = {
    inherit enable;
    package = bifrost-http;
    host = "100.76.29.108";
    port = 8084;
    logLevel = "info";
    settings = { };
    openFirewall = true;
  };

  topology.self = lib.mkIf cfg.enable {
    services.bifrost = {
      name = "BiFrost";
      info = "ai.estin.space";
      icon =
        pkgs.runCommandLocal "bifrost-icon.png"
          {
            buildInputs = [ pkgs.libwebp ];
          }
          ''
            dwebp ${cfg.package.src.outPath}/ui/public/bifrost-icon.webp -o "$out"
          '';
      details.description.text = "LLM Gateway";
    };
  };
}
