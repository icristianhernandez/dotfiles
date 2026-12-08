{
  description = "Stub on-demand-assistant used for CI evaluation";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          on-demand-assistant = pkgs.runCommand "on-demand-assistant-stub" { } "mkdir -p $out";
          gnome-extension = pkgs.runCommand "gnome-extension-stub" { } "mkdir -p $out";
        }
      );
    };
}
