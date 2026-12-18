{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "all-of-create-aeronautics";
  version = "3.4";

  src = fetchurl {
    url = "https://edge.forgecdn.net/files/10024/148/All_of_Create_-_Aeronautics_v${finalAttrs.version}_serverpack.zip";
    hash = "sha256-wjrP0KT99J3RRRDIghZHRl5z5eg/6YVnov8I4A6ZSwM=";
  };

  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src" -d .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    cp -r . "$out"
    runHook postInstall
  '';

  meta = {
    description = "All of Create: Aeronautics server pack";
    homepage = "https://www.curseforge.com/minecraft/modpacks/all-of-create-aeronautics";
    platforms = lib.platforms.linux;
  };
})
