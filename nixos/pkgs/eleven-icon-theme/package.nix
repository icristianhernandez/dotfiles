{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "eleven-icon-theme";
  version = "unstable-2026-12-08";

  src = fetchFromGitHub {
    owner = "mjkim0727";
    repo = "Eleven-icon-theme";
    rev = "fd87ea91a79f4c50fe9564707e4c719fe4afb297";
    hash = "sha256-/gkIbglPr2NdOP+3SrJqkbZgNiBHWJ+gvXvHxszLi3k=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/icons"
    cp -r src/Eleven src/Eleven-Dark src/Eleven-Light "$out/share/icons/"

    # Upstream action links repeat the size directory and point nowhere.
    find "$out/share/icons" -type l -lname '../../16/actions/*' | while read -r link; do
      ln -sfn "../../actions/$(basename "$link")" "$link"
    done
    find "$out/share/icons" -xtype l -delete

    runHook postInstall
  '';

  meta = {
    description = "Windows 11 style icon theme";
    homepage = "https://github.com/mjkim0727/Eleven-icon-theme";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
