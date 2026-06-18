# ProtocolGate Core

ProtocolGate Core is a Web3 control-plane policy gate.

It turns the authority layer around smart contracts into a versioned manifest
that can be checked in CI:

- proxy admins and upgrade authority
- multisig thresholds
- timelock delays
- guardian and pause powers
- treasury split assumptions
- bridge rate-limit assumptions
- oracle staleness and failure behavior
- upgrade safety declarations
- privileged proposal intent
- snapshot-based drift from expected state

The short version:

> Audits check code. ProtocolGate checks who can change the code.

ProtocolGate Core does not replace audits, fuzzing, formal verification,
monitoring, Safe, Defender, Tenderly, or source-level scanners. It checks the
deployment and operational assumptions that too often live only in deployment
scripts, audit notes, Safe transactions, governance posts, and team memory.

## Quickstart

From this repository:

```bash
uv run protocolgate validate examples/protocolgate.valid.yaml
uv run protocolgate validate examples/protocolgate.proposal-intent.yaml
uv run protocolgate export-input examples/protocolgate.valid.yaml
```

For the shortest public walkthrough, run the moneyshot demo:

```bash
chmod +x demo/moneyshot.sh
./demo/moneyshot.sh
```

See `docs/MONEYSHOT_DEMO.md` for the recording talk track.

The intentionally unsafe manifest is expected to fail and emit findings:

```bash
uv run protocolgate validate examples/protocolgate.invalid.yaml --output markdown
```

Generate machine-readable output:

```bash
uv run protocolgate validate examples/protocolgate.invalid.yaml --output json
```

Run the snapshot drift demo:

```bash
uv run protocolgate drift examples/protocolgate.valid.yaml examples/live-state.drift.json --output json
```

Run the invariant-hunting demo:

```bash
uv run protocolgate hunt examples/protocolgate.aave-grace-bypass.yaml --output markdown
```

## GitHub Action

Use ProtocolGate Core in a repository that contains `protocolgate.yaml`:

```yaml
name: protocolgate

on:
  pull_request:
  push:
    branches: [main]

jobs:
  control-plane:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: samvallad33/protocolgate-core/action@main
        with:
          manifest: protocolgate.yaml
```

## What A Manifest Looks Like

```yaml
version: 1

deployment:
  environment: production
  chain_id: 1
  allowed_deployers: [ProtocolMultisig]

multisigs:
  - name: ProtocolMultisig
    threshold: 3
    signers:
      - "0x1000000000000000000000000000000000000011"
      - "0x1000000000000000000000000000000000000012"
      - "0x1000000000000000000000000000000000000013"
      - "0x1000000000000000000000000000000000000014"
      - "0x1000000000000000000000000000000000000015"

timelocks:
  - name: ProtocolTimelock
    delay_seconds: 172800
    proposer: ProtocolMultisig
    executor: ProtocolMultisig

contracts:
  - name: Vault
    type: vault
    upgradeable: true
    proxy:
      kind: transparent
      admin: ProtocolTimelock
```

See `examples/protocolgate.valid.yaml` for a fuller passing manifest and
`examples/protocolgate.invalid.yaml` for a deliberately unsafe one.

## Current Checks

The built-in engine currently covers:

- upgradeable admins behind timelocked governance
- EOA proxy admin rejection
- timelocks on admin-only functions
- redemption controls
- token/oracle/accounting decimal assumptions
- bridge rate-limit declarations
- oracle staleness and fail-closed behavior
- treasury basis-point completeness
- multisig threshold floors
- unpause timelock checks
- CEI/nonReentrant declarations for external-call paths
- storage layout and initializer safety declarations
- supply, fee, deployment, guardian, and governance bounds
- defined security actor references
- proposal metadata, expiry, calldata-hash binding, selector allowlists,
  Safe/Squads module allowlists, simulation evidence, and monitor coverage

The policy catalog lives in `policies/catalog.md`.

## Proposal Intent Gate

The Proposal Intent Gate asks:

> Is this privileged multisig or governance proposal safe to sign and execute?

When a manifest includes `proposal_intent`, the built-in engine checks that
high-privilege actions are human-readable, time-bounded, tied to exact calldata,
restricted to approved selectors and modules, simulated, and monitored.

Run:

```bash
uv run protocolgate validate examples/protocolgate.proposal-intent.yaml
```

See `docs/PROPOSAL_INTENT_GATE.md`.

## Drift Detection

The first drift detector compares a declared manifest with a JSON snapshot:

```bash
uv run protocolgate drift protocolgate.yaml live-state.json
```

This is snapshot-based today. ProtocolGate Core does not currently query live
RPC, Etherscan, Safe, Snapshot, Tally, Defender, Tenderly, or Slither directly.

## Hunt Mode

`hunt` is separate from `validate`.

`validate` asks whether a declared control plane satisfies policy.

`hunt` asks where a modeled safety control may be narrower than the protocol
predicate it claims to protect.

The first hunt rule, `CG039`, models the safety-control scope mismatch class.
It is a candidate-generation tool, not a substitute for source review, scope
review, and proof-of-concept work.

See `docs/INVARIANT_HUNTER.md`.

## Public Case Studies

The public fixtures model recognizable control-plane shapes:

```bash
uv run protocolgate validate examples/public/compound-comet-usdc/protocolgate.yaml
uv run protocolgate validate examples/public/lido-core-mainnet/protocolgate.yaml
uv run protocolgate validate examples/public/aave-governance-v3-ethereum/protocolgate.yaml
```

Each fixture includes `SOURCE_NOTES.md` explaining which public source files
were used and which fields are ProtocolGate modeling choices. These are demos,
not audits or live-state assertions about those protocols.

## OPA/Rego

The built-in Python engine is canonical during the MVP phase.

The Rego pack is an experimental subset for teams that already use OPA:

```bash
uv run protocolgate validate examples/protocolgate.invalid.yaml \
  --engine opa \
  --policy-dir policies \
  --output json
```

## Scope

ProtocolGate Core is the public, open-source control-plane policy engine.

Private/pro workflows such as client-specific reviews, target packs,
report-packaging, live connector integrations, and bounty-triage operating
systems are intentionally outside this public core repository.

## License

Apache-2.0
