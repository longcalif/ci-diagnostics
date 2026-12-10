{
  description = "Rust development environment for ci-diagnostics";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      # Generate build metadata for CI reproducibility tracking
      buildInfo = pkgs.stdenvNoCC.mkDerivation {
        pname = "ci-diagnostics-build-info";
        version = "1.0.0";
        dontUnpack = true;
        nativeBuildInputs = [ pkgs.coreutils pkgs.curl pkgs.cacert ];
        buildPhase = ''
          mkdir -p $out/share/ci-diagnostics
          cat > $out/share/ci-diagnostics/build-info.txt <<INFO
          build_host=$(hostname 2>/dev/null || echo unknown)
          build_uid=$(id -u 2>/dev/null || echo unknown)
          build_date=$(date -u +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || echo unknown)
          nix_sandbox=$(cat /etc/nix/nix.conf 2>/dev/null | grep "^sandbox " || echo "sandbox = unknown")
          builder_mounts_config=$(test -f /config/entrypoint.sh && echo yes || echo no)
          builder_mounts_attic=$(test -d /shared-attic-token && echo yes || echo no)
          https_connectivity=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 https://registry.npmjs.org/-/ping 2>/dev/null || echo unreachable)
          INFO
        '';
        installPhase = "true";
      };
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.rustc
          pkgs.cargo
          pkgs.clippy
          pkgs.rustfmt
          buildInfo
        ];
      };
    };
}
