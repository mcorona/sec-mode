# Contributing

Thank you for helping improve sec-mode. Issues and pull requests are welcome.

## Before you open a pull request

1. Open an issue first for anything beyond a small fix, so we can agree on the approach.
2. Keep each pull request to one concern.
3. Run the checks locally:

   ```sh
   shellcheck -s sh scripts/sec-mode-init tests/test-sec-mode-init.sh
   sh tests/test-sec-mode-init.sh
   claude plugin validate .
   ```

4. Make sure CI is green. The `sec-gates` job runs Semgrep and gitleaks on the whole repository, and it applies to this project the same rules that sec-mode applies to yours.

## Guidelines

- **Changes to the skill** must keep its core guarantee: a gate is reported as passed only on its own exit code 0, and a gate that did not run is reported as `NOT RUN`.
- **Changes to the installer** must stay idempotent and must never overwrite a user's existing hooks or workflows. Add a test to `tests/test-sec-mode-init.sh` for every behavior you change.
- **Dependencies and actions** must be pinned: actions to a full commit SHA, tools to a fixed version.
- **Documentation** is written in clear, plain English. Every number in it must come from real, reproducible output.

## Reporting security issues

Do not use issues or pull requests for vulnerabilities. Follow [SECURITY.md](SECURITY.md).
