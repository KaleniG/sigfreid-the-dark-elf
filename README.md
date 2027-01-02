<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">The Misadventures of Sigfreid the Dark Elf on Tuesday Night</h1>

*The Misadventures of Sigfreid the Dark Elf on Tuesday Night* (2006) by Scott Cawthon is a platform
game with a castle to explore. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `The Misadventures of Sigfreid the Dark Elf on Tuesday Night.7z`. It is not in the
git repository; the zip version of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `The Misadventures of Sigfreid the Dark Elf on Tuesday Night.exe` | `7bf0cad01cd77ebeeb449f07451954816859f15f1759823ab69210484b81e272` |
| `cncs232.dll` | `4448cb76a65999e8122fbd1a430c1ee77d9949985be95bc37e11b26752951921` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/sigfreid-the-dark-elf -- install ~/Downloads/"The Misadventures of Sigfreid the Dark Elf on Tuesday Night.7z"
nix run github:KaleniG/sigfreid-the-dark-elf
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.sigfreid-the-dark-elf = {
  url = "github:KaleniG/sigfreid-the-dark-elf";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.sigfreid-the-dark-elf.nixosModules.default ];
programs.sigfreid-the-dark-elf.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.sigfreid-the-dark-elf.homeManagerModules.default ];
programs.sigfreid-the-dark-elf.enable = true;
```

Rebuild, then install the game itself once:

```sh
sigfreid-the-dark-elf install ~/Downloads/"The Misadventures of Sigfreid the Dark Elf on Tuesday Night.7z"
```

After that, *The Misadventures of Sigfreid the Dark Elf on Tuesday Night* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.sigfreid-the-dark-elf = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/SigfreidTheDarkElf"
                      # null: ~/.local/share/sigfreid-the-dark-elf
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.sigfreid-the-dark-elf`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev xwayland gcc-mingw-w64-i686 libxext-dev libxrandr-dev zenity fluidsynth fluid-soundfont-gm
```

Then, in the folder with this README:

```sh
./sigfreid-the-dark-elf install    # with the file or a folder behind it, if it is somewhere else
./sigfreid-the-dark-elf menu       # adds it to your app menu
./sigfreid-the-dark-elf            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel xorg-x11-server-Xwayland mingw32-gcc libXext-devel libXrandr-devel zenity fluidsynth fluid-soundfont-gm
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 xorg-xwayland mingw-w64-gcc libxext libxrandr zenity fluidsynth soundfont-fluid
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11, `Xwayland`, `zenity`, `i686-w64-mingw32-gcc`, `fluidsynth`
with a sound font. Then use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `The Misadventures of Sigfreid the Dark Elf on
Tuesday Night.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

Arrow keys move, Z jumps, X attacks and S saves. Enter goes on in texts. Escape or Alt + F4 leaves
the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `sigfreid-the-dark-elf play` or `sigfreid-the-dark-elf window`. The
game's picture only has 320x240 points, and the window shows it at three times that size; for
another size, put it behind, for example `sigfreid-the-dark-elf window 640x480`. The window needs a
desktop with Wayland.

All commands:

```
sigfreid-the-dark-elf                  start the game; asks whether to use full screen or a window
sigfreid-the-dark-elf play             start it in full screen
sigfreid-the-dark-elf window [SIZE]    start it in a window, 960x720 if you don't say how large
sigfreid-the-dark-elf install [FILE]   set everything up
sigfreid-the-dark-elf menu             add the game to the app menu (not needed on NixOS)
sigfreid-the-dark-elf status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/sigfreid-the-dark-elf`; to keep it somewhere
else, set `SIGFREIDTHEDARKELF_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove
everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/sigfreid-the-dark-elf.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/sigfreid-the-dark-elf.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**The texts.** What somebody says is in an ordinary text field of Windows, which Wine doesn't
enlarge. And Wine draws the picture of the game above it: you would not see it.
`controls/controls.c`, a small Windows program, looks where it is, and `controls/holes.c` cuts holes
into the picture there. That only works in an X server with the shape of the picture. So on a
desktop with Wayland, the game gets one of its own (`Xwayland`) also in full screen, just as large
as the picture, and the desktop enlarges all of it. `fit.c` sees to it that it keeps its shape. For
a larger window, `frame.c` tells `Xwayland` to have it enlarged, too.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**The music.** It is MIDI: only notes, no sound. Windows has a synthesizer that plays them, Wine
doesn't. So the script starts [FluidSynth](https://www.fluidsynth.org) together with the game. The
instruments come from a sound font: with Nix, that is [GeneralUser
GS](https://schristiancollins.com/generaluser.php), elsewhere the one of your system, so the music
may sound a bit different there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/sigfreid-the-dark-elf/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- GeneralUser GS, which only the Nix package uses: © S. Christian Collins, under
  [its own free license](https://github.com/mrbumpy409/GeneralUser-GS/blob/main/documentation/LICENSE.txt).

`./make-zip "The Misadventures of Sigfreid the Dark Elf on Tuesday Night.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
