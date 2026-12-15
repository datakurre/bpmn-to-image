{
  description = "Render BPMN 2.0 XML to SVG or PNG headlessly (bpmn-js via jsdom)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      overlay = final: prev: {
        bpmn-to-image = final.callPackage ./nix/package.nix { };
      };

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (system: f (nixpkgs.legacyPackages.${system}.extend overlay));
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.bpmn-to-image;
        bpmn-to-image = pkgs.bpmn-to-image;
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe pkgs.bpmn-to-image;
          meta = pkgs.bpmn-to-image.meta;
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.nodejs_22

            # Fonts for SVG-to-PNG rendering (resvg-js needs font files to
            # rasterize text labels; the package also bundles Liberation Sans
            # as a fallback, so these are only needed for closer Arial metrics
            # / broader Unicode coverage during local development).
            pkgs.liberation_ttf
            pkgs.dejavu_fonts

            # Optional runtime enhancement for animated GIF/APNG rendering
            # (see src/token-simulation/ffmpeg.ts): when `ffmpeg` is on PATH,
            # animations use its two-pass palette GIF encoder (better color
            # quality than the bundled pure-JS gifenc) and APNG becomes
            # available. Detected at runtime — plain `npm install` users
            # without ffmpeg still get a working (gifenc-only) GIF encoder.
            pkgs.ffmpeg-headless
          ];
        };
      });

      checks = forAllSystems (pkgs: {
        default = pkgs.bpmn-to-image;
      });

      overlays.default = overlay;
    };
}
