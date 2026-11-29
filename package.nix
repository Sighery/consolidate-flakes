{ stdenvNoCC, makeWrapper, lib, coreutils, curl, findutils, nix, jq, ... }:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "consolidate-flakes";
  version = "0.1.0";

  src = ./main.sh;

  nativeBuildInputs = [ makeWrapper ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp $src $out/bin/consolidate-flakes
    chmod +x $out/bin/consolidate-flakes

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/consolidate-flakes \
      --set PATH ${lib.makeBinPath ([
        coreutils
        curl
        findutils
        nix
        jq
      ])}
  '';

  meta = with lib; {
    homepage = "https://github.com/Sighery/consolidate-flakes";
    description = "Consolidate nixpkgs input in multiple flakes to the same commit";
    mainProgram = "consolidate-flakes";
    license = licenses.mit;
    platforms = platforms.all;
  };
})
