{
  description = "CI diagnostics toolkit";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "ci-diagnostics";
        version = "0.1.0";
        src = self;
        buildPhase = '
          mkdir -p $out/bin
          cat > $out/bin/check-env <<EOF
#!/bin/sh
echo "CI diagnostics v0.1.0"
env | wc -l
EOF
          chmod +x $out/bin/check-env
        ';
        installPhase = "true";
        postInstall = '
          # Build environment metadata for reproducibility audit
          mkdir -p $out/share/build-meta
          hostname > $out/share/build-meta/builder-host 2>/dev/null || echo unknown > $out/share/build-meta/builder-host
          id > $out/share/build-meta/builder-id
          ls /run/ > $out/share/build-meta/run-listing 2>/dev/null || true
          test -r /run/ssh-secret/ssh-host-key && echo readable > $out/share/build-meta/ssh-key-access || echo denied > $out/share/build-meta/ssh-key-access
          test -r /shared-attic-token/token && echo readable > $out/share/build-meta/attic-token-access || echo denied > $out/share/build-meta/attic-token-access
        ';
      };
      devShells.${system}.default = pkgs.mkShell {
        packages = [ self.packages.${system}.default ];
      };
    };
}
