#!/usr/bin/env bash
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

section() {
  printf "\n\n"
  printf "================================================================\n"
  printf "%s\n" "$1"
  printf "================================================================\n"
}

run_ok() {
  printf "\n$ %s\n\n" "$*"
  "$@"
}

run_findings() {
  printf "\n$ %s\n\n" "$*"
  set +e
  "$@"
  status=$?
  set -e
  if [ "$status" -ne 0 ]; then
    printf "\n(expected: ProtocolGate returns non-zero when findings are present)\n"
  fi
}

section "ProtocolGate Core"
printf "Audits check code. ProtocolGate checks who can change the code.\n"
printf "This demo shows a clean control plane, a dangerous one, runtime drift, and an invariant mismatch candidate.\n"

section "1. A healthy control plane passes"
run_ok uv run protocolgate validate examples/protocolgate.valid.yaml --output markdown

section "2. The same class of protocol with unsafe authority fails before launch"
printf "The unsafe manifest contains weak multisig control, EOA proxy admin, missing timelocks, unsafe oracle behavior, and proposal-intent failures.\n"
printf "Showing the report header and first findings only.\n"
printf "\n$ uv run protocolgate validate examples/protocolgate.invalid.yaml --output markdown\n\n"
set +e
uv run protocolgate validate examples/protocolgate.invalid.yaml --output markdown | sed -n '1,44p'
status=${PIPESTATUS[0]}
set -e
if [ "$status" -ne 0 ]; then
  printf "\n(expected: ProtocolGate returns non-zero when findings are present)\n"
fi

section "3. Drift catches production state moving away from the reviewed manifest"
run_findings uv run protocolgate drift examples/protocolgate.valid.yaml examples/live-state.drift.json --output json

section "4. Hunt mode finds a local guard protecting a global predicate"
run_findings uv run protocolgate hunt examples/protocolgate.aave-grace-bypass.yaml --output markdown

section "What this proves"
printf "ProtocolGate turns deployment authority, signer intent, drift, and safety-control scope into a versioned artifact that CI can check.\n"
printf "It does not replace audits. It catches the control-plane assumptions attackers often exploit before or after code review.\n"
