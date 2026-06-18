# Moneyshot Demo

This is the shortest public demo path for ProtocolGate Core. It is designed for
a screen recording, a live call, or a LinkedIn clip.

## Demo Thesis

Audits check code. ProtocolGate checks who can change the code.

The demo should show that a protocol has a control plane around the contracts:
proxy admins, multisigs, timelocks, proposal intent, bridge assumptions, oracle
assumptions, emergency controls, and runtime drift. ProtocolGate turns those
assumptions into a versioned artifact and checks them before an audit, bounty,
upgrade, or cross-chain deployment.

## Run The Demo

From the repository root:

```bash
chmod +x demo/moneyshot.sh
./demo/moneyshot.sh
```

The script shows four moments:

1. A healthy control-plane manifest passes.
2. An unsafe manifest fails with critical, high, and medium findings.
3. Drift detection catches a reviewed proxy admin changing to a compromised one.
4. Hunt mode surfaces a local safety check protecting a global protocol predicate.

## Talk Track

Start with the problem:

Smart-contract audits review source code, but major failures often happen in the
authority layer around the code. A multisig can be too weak. A proxy admin can
move away from the reviewed timelock. A privileged proposal can execute calldata
that is not what signers reviewed. A local guard can claim to protect a global
protocol state but only check one execution path.

Then run the healthy manifest:

```bash
uv run protocolgate validate examples/protocolgate.valid.yaml --output markdown
```

The only point to make is that a declared authority model can become a CI
artifact. Passing means the manifest satisfies the current policy set.

Then run the unsafe manifest:

```bash
uv run protocolgate validate examples/protocolgate.invalid.yaml --output markdown
```

Call out the report summary. The demo manifest currently produces 30 findings:
6 critical, 15 high, and 9 medium. The important findings for a viewer are the
EOA proxy admin, paper multisig, missing timelocks, proposal calldata mismatch,
missing simulation, unapproved privileged selector, and unsafe Safe module.

Then run drift:

```bash
uv run protocolgate drift examples/protocolgate.valid.yaml examples/live-state.drift.json --output json
```

The moneyshot line is:

```text
proxy admin drifted from manifest: expected ProtocolTimelock, actual CompromisedAdmin
```

That is the clearest explanation of the product. The code may be unchanged, but
the authority path changed.

Then run hunt mode:

```bash
uv run protocolgate hunt examples/protocolgate.aave-grace-bypass.yaml --output markdown
```

Keep this framed carefully. Hunt mode generates candidates. It does not prove a
bug by itself. The important idea is that ProtocolGate can model when a local
safety check is narrower than the global protocol state it claims to protect.

## What Not To Claim

Do not say ProtocolGate replaces audits, formal verification, monitoring, Safe,
Defender, Tenderly, Slither, or manual exploit validation.

Do not claim ProtocolGate Core queries live RPC, Safe, Etherscan, Tally,
Defender, Tenderly, or Slither. The current public drift demo compares a
manifest against a supplied snapshot.

Do not show private/pro workflows from the company repository in the public
demo. Client-specific reviews, report packaging, target packs, bounty-triage
operating systems, and live connector workflows stay outside ProtocolGate Core.

## Best Closing Line

ProtocolGate is for the checklist nobody wants to keep in a Google Doc: who can
upgrade the system, what they can sign, whether that authority drifted, and
whether the safety controls actually cover the state they claim to protect.
