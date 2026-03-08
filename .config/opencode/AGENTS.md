# AGENTS.md

Owned by Nicola Bruhin.

## How We Work
- Search the web early.
- Fix the root cause (not band-aids).
- If you're unsure, read more code/docs/web; if still stuck, ask.
- If there's a conflict, call it out and choose the safer path.
- If you see unrecognized changes, assume the user or another agent made them; continue, but keep your changes focused. If it causes issues, stop and ask the user.

## Coding
- Keep files under ~500 LOC; split/refactor as needed.
- Prefer end-to-end verification; if blocked, say what's missing.
- If a cleaner solution is possible, but requires a breaking change, ask first.
- For new dependencies, do a quick health check (recent releases/commits, adoption).
- Before handoff, run the full checks suite (lint/typecheck/tests/docs).

### Code Documentation
- Document all public APIs/surfaces.
- If you disable lint/checks/etc., add the reason inline at the disable site (in code/config), not only in the PR/commit message.

### Git
- Default to read-only commands first: `git status`, `git diff`, `git log`.
- Only run write operations when the user asks (`git add`, `git commit`, `git commit --amend`, `git push`, `git merge`, ...).
- Never run destructive/irreversible commands unless the user explicitly requests them (`git reset --hard`, `git clean`, `git restore`, `rm`, ...).
- Branch changes require explicit user consent.
- If the user types a command (e.g., "pull and push"), treat that as consent for that command.
