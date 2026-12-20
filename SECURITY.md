# Security Policy

## Supported Versions

We support the **latest release** and the active development branch with
security updates. We use [semantic versioning](https://semver.org/)
(MAJOR.MINOR.PATCH).

| Version | Supported |
| ------- | --------- |
| Latest release | :white_check_mark: |
| Older releases | :x: |

When a vulnerability is fixed, we release a new patch version. Please upgrade
to the latest release to receive security fixes.

## Operator note: CVE-2026-98432

This repository deploys **pgwd**, which can open an HTTP listener on Linux. Patch the host or node kernel. Details: [README — Linux kernel and MPTCP](README.md#linux-kernel-and-mptcp-cve-2026-98432). Report **new** product vulnerabilities privately as below; this CVE is a public kernel issue.

## Reporting a Vulnerability

**Do not open a public issue** for security vulnerabilities.

- **Preferred:** Use [GitHub Security Advisories](https://github.com/hrodrig/pgwd/security/advisories/new) to report privately.
- **Alternative:** Contact the maintainer via [github.com/hrodrig](https://github.com/hrodrig) with:
  - clear description
  - impact
  - steps to reproduce

## What to expect

- We acknowledge your report as soon as possible.
- We investigate and work on a fix.
- For accepted reports, we coordinate disclosure and credit (unless you prefer anonymity).
