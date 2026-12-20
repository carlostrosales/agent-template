{
  description = "Project dev shell: the toolchain for humans, agents and CI";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      # Mac, atlas (Raspberry Pi) and GitHub Actions runners.
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            just
            git
            jq
            shellcheck
            # Add this project's toolchain, for example:
            #   python3 uv ruff
            #   go gopls golangci-lint
            #   nodejs pnpm
          ];
        };
      });

      formatter = forAll (pkgs: pkgs.nixfmt-rfc-style);
    };
}
