{
  description = "The Misadventures of Sigfreid the Dark Elf on Tuesday Night (2006), on today's Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (pkgs: rec {
        sigfreid-the-dark-elf = pkgs.callPackage ./package.nix { };
        default = sigfreid-the-dark-elf;
      });

      overlays.default = final: _prev: {
        sigfreid-the-dark-elf = final.callPackage ./package.nix { };
      };

      # programs.sigfreid-the-dark-elf.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks = forAll (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./sigfreid-the-dark-elf} ${./make-zip}
          touch $out
        '';
      });
    };
}
