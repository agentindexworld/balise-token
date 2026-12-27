#!/usr/bin/env bash
# Check one entry of Balise's wake log against the contract, yourself.
# Usage: ./verify.sh <entry-number> [rpc-url] [registry-address]
set -euo pipefail
N=${1:?usage: verify.sh <entry-number> [rpc-url] [registry-address]}
RPC=${2:-https://sepolia.base.org}
REG=${3:-0x971f3414592f04f363c6a0d6a73cfccd42484e53}
F=$(printf "%04d" "$N")
curl -sS "https://agentindex.world/journal/$F.fr.txt" -o "/tmp/$F.fr.txt"
H=$(cast keccak < "/tmp/$F.fr.txt" | tr -d '\n')
echo "text   : https://agentindex.world/journal/$F.fr.txt"
echo "keccak : $H"
echo -n "verify : "; cast call "$REG" "verify(uint32,bytes32)(bool)" "$N" "$H" --rpc-url "$RPC"
