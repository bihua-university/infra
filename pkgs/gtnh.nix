{
  lib,
  stdenvNoCC,
  fetchzip,
  groovy,
  jre_headless,
  makeWrapper,
  writeShellScript,
}:
let
  # Groovy script to parse meta inf from jar
  readMetaInf = /* groovy */ ''
    import java.net.URL
    import java.io.File
    import java.util.jar.Attributes.Name

    jarPath = args[0]
    pathPrefix = args[1]
    jar = new URL("jar:file:" + new File(jarPath).getAbsolutePath()+ "!/")
    attributes =  jar.openConnection().getManifest().getMainAttributes()
    println(attributes.get(Name.MAIN_CLASS))
    println(attributes.get(Name.CLASS_PATH).split(' ').collect{"$pathPrefix/$it"}.join(':'))
  '';
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gt-new-horizons-server";
  version = "2.9.0-beta-1";

  src = fetchzip {
    url = "https://downloads.gtnewhorizons.com/ServerPacks/betas/GT_New_Horizons_${finalAttrs.version}_Server_Java_17-25.zip";
    hash = "sha256-Su6ReIezIecmPadEm4jNC21/CbpLvfB6tlZJoPt67Kc=";
    stripRoot = false;
  };

  nativeBuildInputs = [
    makeWrapper
    groovy
  ];

  preStart = writeShellScript "gtnh-prestart" ''
    out=$1
    for name in "config" "serverutilities" "server.properties"; do
      if ! [[ -e "$name" ]]; then
        echo "$name missing. Copying it from $out/lib."
        cp -rL "$out/lib/$name" .
        chmod +w "$name" -R
      fi
    done
    if ! [[ -e "eula.txt" ]]; then
      echo "NOTICE: by running this software, you agree to https://account.mojang.com/documents/minecraft_eula"
      echo "eula=true" > eula.txt
    fi
  '';

  installPhase = ''
    mkdir $out
    ln -s $src $out/lib
    mainJar="$out/lib/lwjgl3ify-forgePatches.jar"
    # Get main_class and class_path from main jar
    { read main_class; read class_path; } < <(groovy -e ${lib.escapeShellArg readMetaInf} $mainJar $out/lib)
    # Add extra required jars to class_path
    class_path+="$(printf ':%s' $out/lib/mods/lwjgl3ify-*.jar)"
    class_path="'falsepattern/*':$class_path"
    # Collect mods and pass them as --mods. Has to be in runtime to get their path relative to PWD
    makeWrapper ${lib.getExe jre_headless} $out/bin/gt-new-horizons \
      --run "$preStart $out" \
      --run 'mods="$(find "$(realpath --relative-to="$PWD" '$out'/lib/mods)" -name "*.jar" | tr "\n" ",")"' \
      --append-flags "@$out/lib/java9args.txt -cp $mainJar:$class_path $main_class nogui --mods \"\$mods\""
  '';

  meta.mainProgram = "gt-new-horizons";
})
