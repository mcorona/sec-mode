# Security policy

sec-mode is a security tool, so a flaw in it can give its users false confidence. Reports are welcome and are treated as a priority.

## Scope

- The `sec-mode` skill (`plugins/sec-mode/skills/sec-mode/SKILL.md`): rules that would lead an agent to produce insecure code, or to report a gate as passed when it did not run.
- The installer (`scripts/sec-mode-init`) and the hook it installs: anything that weakens, bypasses, or silently disables a gate, or that modifies files it should not touch.
- The generated CI workflow: anything that lets unreviewed code or dependencies run with more trust than intended.

`lab/vuln.py` is intentionally vulnerable. Findings in that file are expected and are not vulnerabilities in sec-mode.

## Reporting a vulnerability

Please **do not open a public issue**. Report privately through GitHub's [private vulnerability reporting](https://github.com/mcorona/sec-mode/security/advisories/new) for this repository.

Include what you found, how to reproduce it, and the impact you expect. You will receive an acknowledgment within 7 days. Once a fix is available, the advisory will be published with credit to you, unless you prefer to remain anonymous.

## Supported versions

Only the latest release receives security fixes.
