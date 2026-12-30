# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.sigfreid-the-dark-elf;
in
{
  options.programs.sigfreid-the-dark-elf = {
    enable = lib.mkEnableOption "The Misadventures of Sigfreid the Dark Elf on Tuesday Night (2006), with Wine. The game itself is added afterwards, with `sigfreid-the-dark-elf install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/SigfreidTheDarkElf";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/sigfreid-the-dark-elf.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.sigfreid-the-dark-elf) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
