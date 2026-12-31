{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
  # Where the game is kept, e.g. "$HOME/Games/SigfreidTheDarkElf".
  # null: ~/.local/share/sigfreid-the-dark-elf
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "SIGFREIDTHEDARKELF_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export SIGFREIDTHEDARKELF_DIR="''${SIGFREIDTHEDARKELF_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "sigfreid-the-dark-elf";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./sigfreid-the-dark-elf ./icon.png ./bars.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "sigfreid-the-dark-elf";
      desktopName = "The Misadventures of Sigfreid the Dark Elf on Tuesday Night";
      comment = "Sigfreid had better stayed at home";
      exec = "sigfreid-the-dark-elf";
      icon = "sigfreid-the-dark-elf";
      categories = [ "Game" ];
      startupWMClass = "the misadventures of sigfreid the dark elf on tuesday night.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 sigfreid-the-dark-elf $out/bin/sigfreid-the-dark-elf
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/sigfreid-the-dark-elf.png
    install -Dm755 bars $out/libexec/sigfreid-the-dark-elf/bars
    install -Dm755 cover $out/libexec/sigfreid-the-dark-elf/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/sigfreid-the-dark-elf ${lib.escapeShellArgs wrapperArgs} --set SIGFREIDTHEDARKELF_BARS $out/libexec/sigfreid-the-dark-elf/bars --set SIGFREIDTHEDARKELF_COVER $out/libexec/sigfreid-the-dark-elf/cover
  '';

  meta = {
    description = "Setup and launcher for The Misadventures of Sigfreid the Dark Elf on Tuesday Night (2006) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/sigfreid-the-dark-elf";
    license = lib.licenses.mit;
    mainProgram = "sigfreid-the-dark-elf";
    platforms = [ "x86_64-linux" ];
  };
}
