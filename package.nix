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
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
, libxext
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/SigfreidTheDarkElf".
  # null: ~/.local/share/sigfreid-the-dark-elf
, gameFolder ? null
}:

let
  # A small Windows program that looks where the fields and lists of the game are
  controls = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "sigfreid-the-dark-elf-controls";
    src = ./controls;
    buildPhase = "$CC -O2 -Wall -Wextra -static -o controls.exe controls.c";
    installPhase = "install -Dm644 -t $out controls.exe";
  };

  wrapperArgs = [
    "--set" "SIGFREIDTHEDARKELF_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity fluidsynth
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
    fileset = lib.fileset.unions [ ./sigfreid-the-dark-elf ./icon.png ./bars.c ./frame.c ./cover.c ./fit.c ./controls ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxext libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -shared -fPIC -o fit.so fit.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    $CC -O2 -Wall -Wextra -o holes controls/holes.c -lX11 -lXext
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "sigfreid-the-dark-elf";
      desktopName = "The Misadventures of Sigfreid the Dark Elf on Tuesday Night";
      comment = "Sigfreid had better stayed at home";
      exec = "sigfreid-the-dark-elf choose";
      icon = "sigfreid-the-dark-elf";
      categories = [ "Game" ];
      startupWMClass = "the misadventures of sigfreid the dark elf on tuesday night.exe";
      actions.full = { name = "Play in Full Screen"; exec = "sigfreid-the-dark-elf play"; };
      actions.window = { name = "Play in a Small Window"; exec = "sigfreid-the-dark-elf window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 sigfreid-the-dark-elf $out/bin/sigfreid-the-dark-elf
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/sigfreid-the-dark-elf.png
    install -Dm755 bars $out/libexec/sigfreid-the-dark-elf/bars
    install -Dm755 frame.so $out/libexec/sigfreid-the-dark-elf/frame.so
    install -Dm755 fit.so $out/libexec/sigfreid-the-dark-elf/fit.so
    install -Dm755 cover $out/libexec/sigfreid-the-dark-elf/cover
    install -Dm755 holes $out/libexec/sigfreid-the-dark-elf/holes
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/sigfreid-the-dark-elf ${lib.escapeShellArgs wrapperArgs} --set SIGFREIDTHEDARKELF_BARS $out/libexec/sigfreid-the-dark-elf/bars --set SIGFREIDTHEDARKELF_FRAME $out/libexec/sigfreid-the-dark-elf/frame.so --set SIGFREIDTHEDARKELF_FIT $out/libexec/sigfreid-the-dark-elf/fit.so --set SIGFREIDTHEDARKELF_COVER $out/libexec/sigfreid-the-dark-elf/cover --set SIGFREIDTHEDARKELF_CONTROLS ${controls}/controls.exe --set SIGFREIDTHEDARKELF_HOLES $out/libexec/sigfreid-the-dark-elf/holes --set SIGFREIDTHEDARKELF_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for The Misadventures of Sigfreid the Dark Elf on Tuesday Night (2006) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/sigfreid-the-dark-elf";
    license = lib.licenses.mit;
    mainProgram = "sigfreid-the-dark-elf";
    platforms = [ "x86_64-linux" ];
  };
}
