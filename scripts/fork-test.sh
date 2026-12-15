#!/usr/bin/env bash
# Runs every exercise against its pin contract on a local anvil fork of Base Sepolia (no key, nothing sent on chain).
# Each exercise uses a fresh impersonated account so earlier pins don't affect later ones.
set -u
cd "$(dirname "$0")/.."
PORT=${PORT:-8570}; R=http://127.0.0.1:$PORT
anvil --fork-url https://sepolia.base.org --port $PORT --silent >/dev/null 2>&1 &
ANVIL=$!; trap 'kill $ANVIL 2>/dev/null' EXIT
for i in $(seq 1 60); do cast chain-id --rpc-url $R >/dev/null 2>&1 && break; sleep 1; done
forge build >/dev/null 2>&1 || { echo "build failed"; exit 1; }
n=0; pass=0
tail -n +2 pins.csv | tr -d '\r' | while IFS=, read key contract pin name; do
  n=$((n+1)); A=$(printf '0x%040x' $((0xba5e0000 + n)))
  cast rpc anvil_setBalance $A 0xDE0B6B3A7640000 --rpc-url $R >/dev/null
  cast rpc anvil_impersonateAccount $A --rpc-url $R >/dev/null
  file=${contract%%:*}; cname=${contract##*:}
  bc=$(python -c "import json,sys;print(json.load(open(sys.argv[1]))['bytecode']['object'])" "out/$(basename $file)/$cname.json")
  addr=$(cast send --rpc-url $R --unlocked --from $A --create $bc --json | python -c "import json,sys;print(json.load(sys.stdin)['contractAddress'])")
  st=$(cast send --rpc-url $R --unlocked --from $A $pin 'testContract(address)' $addr --gas-limit 25000000 --json 2>/dev/null | python -c "import json,sys;print(json.load(sys.stdin)['status'])" 2>/dev/null)
  held=$(cast call --rpc-url $R $pin 'balanceOf(address)(uint256)' $A)
  [ "$held" = "1" ] && r=PASS || r=FAIL
  printf '%-13s %-4s tx=%s held=%s\n' "$key" "$r" "$st" "$held"
done
