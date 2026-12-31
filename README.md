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
sudo apt install wine wine32:i386 7zip xdotool gcc libx11-dev libxrandr-dev
```

Then, in the folder with this README:

```sh
./sigfreid-the-dark-elf install    # with the file or a folder behind it, if it is somewhere else
./sigfreid-the-dark-elf menu       # adds it to your app menu
./sigfreid-the-dark-elf            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool gcc libX11-devel libXrandr-devel
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool gcc libx11 libxrandr
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `gcc` with the headers of X11. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `The Misadventures of Sigfreid the Dark Elf on
Tuesday Night.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

**Keys.** Arrow keys move, Enter goes on in menus and texts; Shift and Ctrl are the usual keys for
actions in games made with this engine. In many of them, Ctrl + Y opens a window where you can
choose other keys or a gamepad. Escape or Alt + F4 leaves the game.

All commands:

```
sigfreid-the-dark-elf                  start the game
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

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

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

`./make-zip "The Misadventures of Sigfreid the Dark Elf on Tuesday Night.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
