{
  lib,
  stdenvNoCC,
  fetchzip,
  fetchurl,
  unzip,
  gradle_9,
  jdk25,
  zulu8,
  zulu17,
  zulu21,
}:

let
  pname = "worldedit-gtnh";
  version = "0.0.10";
  gradle = gradle_9.override {
    java = jdk25;
    javaToolchains = [
      (zulu8.override { gtkSupport = false; })
      zulu17
      zulu21
      jdk25
    ];
  };
  mcpSrg = fetchurl {
    url = "https://maven.minecraftforge.net/de/oceanlabs/mcp/mcp/1.7.10/mcp-1.7.10-srg.zip";
    hash = "sha256-1J31xEXc8AraUyqzsOQoO/SwWsE/IQZHZY39POyLNMI=";
  };
  mcpStable = fetchurl {
    url = "https://maven.minecraftforge.net/de/oceanlabs/mcp/mcp_stable/12-1.7.10/mcp_stable-12-1.7.10.zip";
    hash = "sha256-g9MDqABxWCzQfUGzWqd8F41gmifGnIRyt5RjbrUJBbA=";
  };
  mcVersionJson = fetchurl {
    url = "https://launchermeta.mojang.com/v1/packages/ed5d8789ed29872ea2ef1c348302b0c55e3f3468/1.7.10.json";
    hash = "sha256-Jlx+R6rUx09ghaSWZ9OoKPSNY/SE3vKucLXkJuW3y6Y=";
  };
  mcClient = fetchurl {
    url = "https://launcher.mojang.com/v1/objects/e80d9b3bf5085002218d4be59e668bac718abbc6/client.jar";
    hash = "sha256-pPwihGV1ROD0vMlk+SfC/aPjogUXjtHV1YiDqvl4DM4=";
  };
  mcServer = fetchurl {
    url = "https://launcher.mojang.com/v1/objects/952438ac4e01b4d115c5fc38f891710c4941df29/server.jar";
    hash = "sha256-xwhw8AxAJNgp4VT35fTohbAt2HmRcmozCNgfUTly8/w=";
  };
  fernflowerArchive = fetchurl {
    url = "https://files.minecraftforge.net/fernflower-fix-1.0.zip";
    hash = "sha256-exiEPew0BGOn4AxJMl16aoYhod5q5kpKKC1imwJj0Kw=";
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname version;

  src = fetchzip {
    url = "https://github.com/GTNewHorizons/worldedit-gtnh/archive/refs/tags/v${version}.tar.gz";
    hash = "sha256-XqTm2HhA+uaV13PezPkeTFkDAtM88wUBX9bs+Kv4g40=";
    stripRoot = true;
  };

  postPatch = ''
    printf '\ngtnh.modules.gitVersion = false\n' >> gradle.properties
    printf '\ngtnh.settings.blowdryerTag = LOCAL\n' >> gradle.properties
    printf '\nproject.ext.modVersion = "v${version}"\n' >> build.gradle
  '';

  nativeBuildInputs = [
    gradle
    unzip
  ];

  preBuild = ''
    cache="$GRADLE_USER_HOME/caches/minecraft/de/oceanlabs/mcp"
    install -Dm644 ${mcpSrg} "$cache/mcp/1.7.10/mcp-1.7.10-srg.zip"
    install -Dm644 ${mcpStable} "$cache/mcp_stable/12/mcp_stable-12-1.7.10.zip"
    unzip -o ${mcpStable} -d "$cache/mcp_stable/12" >/dev/null
    cache="$GRADLE_USER_HOME/caches/retro_futura_gradle/mc-vanilla"
    install -Dm644 ${mcVersionJson} "$cache/1.7.10.json"
    install -Dm644 ${mcClient} "$cache/1.7.10/client.jar"
    install -Dm644 ${mcServer} "$cache/1.7.10/server.jar"
    install -d "$GRADLE_USER_HOME/caches/retro_futura_gradle/mcp"
    unzip -p ${fernflowerArchive} fernflower.jar \
      > "$GRADLE_USER_HOME/caches/retro_futura_gradle/mcp/fernflower.jar"
  '';

  mitmCache = gradle.fetchDeps {
    inherit pname;
    pkg = finalAttrs.finalPackage;
    data = ./worldedit-gtnh-deps.json;
  };

  gradleFlags = [
    "--no-configuration-cache"
    "-x"
    "downloadVanillaJars"
    "-x"
    "spotlessJava"
    "-x"
    "spotlessCheck"
  ];
  gradleBuildTask = "build";

  installPhase = ''
    runHook preInstall
    install -Dm644 "build/libs/worldedit-v${version}.jar" \
      "$out/share/java/worldedit-v${version}.jar"
    runHook postInstall
  '';

  meta = {
    description = "WorldEdit fork for GT New Horizons";
    homepage = "https://github.com/GTNewHorizons/worldedit-gtnh";
    license = lib.licenses.gpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
  };
})
