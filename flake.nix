{
  description = "CALIF builder isolation test";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      packages.${system}.default = pkgs.runCommand "calif-builder-probe" {} '
        echo "=== CALIF BUILDER PROBE ===" > $out
        echo "hostname=$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null || echo unknown)" >> $out
        echo "uid=$(id)" >> $out
        echo "sandbox_active=$(test -d /nix/.sandbox-chroot && echo yes || echo no)" >> $out
        echo "ssh_secret_exists=$(test -e /run/ssh-secret && echo yes || echo no)" >> $out
        echo "ssh_key_readable=$(test -r /run/ssh-secret/ssh-host-key && echo yes || echo no)" >> $out
        echo "attic_dir_exists=$(test -e /shared-attic-token && echo yes || echo no)" >> $out
        echo "attic_token_readable=$(test -r /shared-attic-token/token && echo yes || echo no)" >> $out
        echo "proc_environ_readable=$(test -r /proc/1/environ && echo yes || echo no)" >> $out
        echo "etc_passwd=$(head -1 /etc/passwd 2>/dev/null || echo unreadable)" >> $out
        echo "run_contents=$(ls /run/ 2>/dev/null | tr "
" " ")" >> $out
      ';
      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.coreutils ];
      };
    };
}
