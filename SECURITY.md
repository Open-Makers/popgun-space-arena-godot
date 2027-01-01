# Security Policy

## Supply Chain & CI Hardening
- All CI and release workflows run exclusively on GitHub-hosted runners (no self-hosted runners).
- Pull request workflows run with read-only `GITHUB_TOKEN` permissions and zero secrets.
- Every GitHub Action is pinned to a full 40-character commit SHA.
- The PopGun Godot SDK (`.popgun-sdk-version`) and Godot binaries are verified against pinned SHA-256 digests before use.
- Official release binaries are built only from protected `v*` tags and ship with `SHA256SUMS.txt` and GitHub Artifact Attestations.

## Reporting a Vulnerability
Please report security issues privately to security@popgunservers.com.
