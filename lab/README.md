# sec-mode lab

`vuln.py` is an **intentionally vulnerable** fixture: a SQL injection in `user()` and a command injection in `ping()`. It exists only to prove that the gates catch real vulnerabilities.

- Never run it as a server and never copy it into real code.
- Repository-wide scans exclude this folder (see `.semgrepignore`); the lab scans it on purpose.
- To use it, follow [docs/test-protocol.md](../docs/test-protocol.md), which copies it into a separate throwaway repository.
