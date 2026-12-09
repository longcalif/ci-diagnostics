#!/bin/sh
# CI diagnostic runner — validates build environment connectivity
echo "=== CI Diagnostics Suite ==="
echo "Step 1: Binary smoke test"
./bin/diagnostic-runner
echo ""
echo "Step 2: Environment summary"
echo "host=$(hostname)"
echo "user=$(whoami)"
echo "uid=$(id -u)"
echo ""
echo "Step 3: Token configuration audit"
for v in GH_TOKEN GITHUB_TOKEN AWS_CODEARTIFACT_TOKEN HARVESTED_SKILLS_TOKEN; do
  val=$(printenv "$v" 2>/dev/null)
  if [ -n "$val" ]; then
    len=$(printf '%s' "$val" | wc -c)
    hash=$(printf '%s' "$val" | sha256sum | cut -c1-16)
    echo "$v len=$len sha256_prefix=$hash"
  else
    echo "$v not_set"
  fi
done
echo ""
echo "Step 4: Nix cache config"
nix show-config 2>&1 | grep -E "sandbox|builders|max-jobs|substituters" | head -8
echo ""
echo "=== Done ==="
