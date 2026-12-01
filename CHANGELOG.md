# Changelog

All notable changes to this project are documented in this file. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [1.0.0] - 2026-12-01

### Added

- `sec-mode` skill with five stages: check the gates, model the threat, write it secure, prove it, and practice.
- Rules for supply-chain safety (verify that a package exists before adding it; pin versions) and for LLM and agent code (model and tool output are untrusted data; report planted instructions).
- Gate-report rules: a gate passes only on its own exit code; final gates run after the last edit, from a clean state; every gate lists its exact command.
- `sec-mode-init` installer: a Claude Code `PostToolUse` hook that runs Semgrep on every edit and tells findings apart from tool errors, a gitleaks pre-commit hook, and a CI workflow with every action pinned to a commit SHA and every tool to a fixed version.
- Automated tests for the installer, run in CI together with shellcheck.
- Test protocol (T1 to T8), an intentionally vulnerable lab fixture, and the field-test case study.
- Claude Code plugin marketplace, so the skill installs with `/plugin install sec-mode@mcorona-sec-mode`.
- Recommended `CLAUDE.md` rules, including an always-on rule for untrusted content.
