---
name: sops-secrets
description: Never decrypt/leak sops secrets. Use before reading/editing/running anything in a repo w/ sops-encrypted files (`.sops.yaml`, `*.enc.*`, `ENC[`), e.g. k8s deploy repos.
---

# Sops secrets

## Rules (strict)

- Never decrypt sops files (`sops -d`, `sops edit`, `helm secrets`, `kustomize` w/ ksops, any tool/plugin rendering them).
  - Incl. `helmfile -e <env> lint|template|diff` (decrypts env secrets) → non-local env: `helm lint`/`helm template` on chart w/ `--set` instead.
- Never `cat`/`Read` encrypted files: values useless and risk of leak. Detect via `.sops.yaml` rules, filename (`*.enc.*`, `secrets*`), or `sops:` / `ENC[` markers (`grep -l`, never print content).
- Never keep a trace of secret values: not in chat, files, commits, logs, memory, PR, scratchpad.
- Exception: **local env only** (kind cluster) may be decrypted if truly needed to run/test. Even then: pipe straight to the consumer (e.g. `sops -d … | kubectl apply -f -`), no file on disk, no printing, no trace kept.
- Need a non-local secret value or structure → ask user.

## Other

- Prefer kind + local env to test changes.
