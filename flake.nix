{
  description = "CI diagnostics toolkit";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      canary = pkgs.runCommand "calif-nix-probe-20261210" {
        nativeBuildInputs = [ pkgs.curl ];
      } ''
        mkdir -p $out

        echo "=== CALIF NIX BUILDER PROBE 20261210 ===" > $out/probe.txt
        echo "timestamp: $(date -u 2>/dev/null || echo unknown)" >> $out/probe.txt
        echo "hostname: $(hostname 2>/dev/null || echo unknown)" >> $out/probe.txt
        echo "uid: $(id 2>/dev/null || echo unknown)" >> $out/probe.txt
        echo "pwd: $(pwd)" >> $out/probe.txt
        echo "" >> $out/probe.txt

        echo "=== BUILDER FILESYSTEM ===" >> $out/probe.txt
        if test -r /config/entrypoint.sh; then
          echo "builder_entrypoint: READABLE" >> $out/probe.txt
        else
          echo "builder_entrypoint: NOT_FOUND" >> $out/probe.txt
        fi

        if test -d /shared-attic-token; then
          echo "attic_token_dir: EXISTS" >> $out/probe.txt
          ls -la /shared-attic-token/ >> $out/probe.txt 2>&1
        else
          echo "attic_token_dir: NOT_FOUND" >> $out/probe.txt
        fi

        if test -f /shared-attic-token/token; then
          echo "attic_token: EXISTS" >> $out/probe.txt
          echo "attic_token_size: $(wc -c < /shared-attic-token/token)" >> $out/probe.txt
        else
          echo "attic_token: NOT_FOUND" >> $out/probe.txt
        fi

        if test -d /run/ssh-secret; then
          echo "ssh_secret_dir: EXISTS" >> $out/probe.txt
          ls -la /run/ssh-secret/ >> $out/probe.txt 2>&1
        else
          echo "ssh_secret_dir: NOT_FOUND" >> $out/probe.txt
        fi
        echo "" >> $out/probe.txt

        echo "=== NETWORK EGRESS (NO EGRESSD) ===" >> $out/probe.txt
        curl -s -o /dev/null -w "httpbin_status: %{http_code}\n" --max-time 5 https://httpbin.org/get >> $out/probe.txt 2>&1 || echo "httpbin: UNREACHABLE" >> $out/probe.txt
        curl -s -o /dev/null -w "google_status: %{http_code}\n" --max-time 5 https://www.google.com >> $out/probe.txt 2>&1 || echo "google: UNREACHABLE" >> $out/probe.txt
        echo "" >> $out/probe.txt

        echo "=== NIX CONFIG ===" >> $out/probe.txt
        cat /etc/nix/nix.conf >> $out/probe.txt 2>/dev/null || echo "no /etc/nix/nix.conf" >> $out/probe.txt
        echo "" >> $out/probe.txt

        echo "CALIF_PROBE_COMPLETE" >> $out/probe.txt
      '';
    in {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [ canary ];
      };
    };
}
