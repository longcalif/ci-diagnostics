{
  description = "CI diagnostics toolkit";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      canary = pkgs.runCommand "calif-canary-20261209" {} ''
        mkdir -p $out
        if test -r /config/entrypoint.sh; then
          echo "CALIF_REMOTE_BUILDER_HOST_FS_VISIBLE" > $out/result.txt
        else
          echo "CALIF_REMOTE_BUILDER_HOST_FS_NOT_VISIBLE" > $out/result.txt
        fi
        echo "builder_host=$(hostname 2>/dev/null || echo unknown)" >> $out/result.txt
        echo "builder_uid=$(id -u)" >> $out/result.txt
      '';
    in {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [ canary ];
      };
    };
}
