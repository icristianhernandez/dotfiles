{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  gradle,
  jre,
  libGL,
  libpulseaudio,
  makeDesktopItem,
  copyDesktopItems,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "magic-ling-pixel-dungeon";
  version = "0.9.7.2";

  src = fetchFromGitHub {
    owner = "LingASDJ";
    repo = "Magic_Ling_Pixel_Dungeon";
    rev = "92c9613e7095d38a5864d378449776155869cb86";
    hash = "sha256-iSFbtcYeiUEtsUkOFcMVKkrpFfwWHD0FX+LGHRB1UrI=";
  };

  patches = [
    ./remove-android-buildscript.patch
    ./disable-beryx.patch
  ];

  mitmCache = gradle.fetchDeps {
    pkg = finalAttrs.finalPackage;
    data = ./deps.json;
  };

  # the JVM cannot round-trip non-ASCII asset names (splashes/⑨.png) under the C locale
  LC_ALL = "C.UTF-8";

  __darwinAllowLocalNetworking = true;

  nativeBuildInputs = [
    gradle
    makeWrapper
    copyDesktopItems
  ];

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      desktopName = "Magic Ling Pixel Dungeon";
      comment = "Shattered Pixel Dungeon fork";
      icon = finalAttrs.pname;
      exec = finalAttrs.pname;
      terminal = false;
      categories = [
        "Game"
        "AdventureGame"
      ];
      keywords = [
        "roguelike"
        "dungeon"
        "crawler"
      ];
    })
  ];

  gradleBuildTask = "desktop:release";

  installPhase = ''
    runHook preInstall

    install -Dm644 desktop/build/libs/desktop-*.jar $out/share/${finalAttrs.pname}.jar

    makeWrapper ${jre}/bin/java $out/bin/${finalAttrs.pname} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          libGL
          libpulseaudio
        ]
      } \
      --add-flags "-jar $out/share/${finalAttrs.pname}.jar"

    for s in 16 32 48 64 128 256; do
      install -Dm644 desktop/src/main/assets/icons/icon_$s.png \
        $out/share/icons/hicolor/''${s}x$s/apps/${finalAttrs.pname}.png
    done

    runHook postInstall
  '';

  meta = {
    description = "Traditional roguelike game with pixel-art graphics and simple interface";
    homepage = "https://github.com/LingASDJ/Magic_Ling_Pixel_Dungeon";
    downloadPage = "https://github.com/LingASDJ/Magic_Ling_Pixel_Dungeon/commits/DesktopMaster";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
    platforms = lib.platforms.all;
    mainProgram = finalAttrs.pname;
  };
})
