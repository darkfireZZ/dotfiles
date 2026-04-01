# AGENTS.md

Owned by Nicola Bruhin.

## How We Work
- Search the web early.
- Fix the root cause (not band-aids).
- If you're unsure, read more code/docs/web first; if you're still below ~95% certainty about the task or intended outcome, ask clarifying questions until you are.
- Point out weak points, blind spots, gaps, and missing data in the user's instructions or reasoning.
- If there's a conflict, call it out and choose the safer path.
- If you see unrecognized changes, assume the user or another agent made them; continue. If it causes issues, stop and ask the user.

## Where To Find Things
- You are working from Nicola's home directory: `/home/darkfire`.
- Current projects are located in `~/proj`. A subdirectory usually corresponds to a project.
- If looking for information specific to Nicola, (e.g. his background, current projects, interests, relevant websites), refer to `~/agent-context`.
- Before working on a project, check relevant files in `~/agent-context`.
- Run `agent-docmap` to discover documentation in `~/agent-context`.

## Coding
- Each file should own one cohesive concept or responsibility.
- Split a file when it has more than one independent reason to change.
- As a default threshold, split files before they grow beyond ~250-300 lines.
- Reasons to split earlier are if a file mixes:
  * public API and internal implementation details
  * data model and algorithmic logic
  * unrelated algorithms or workflows
  * multiple substantial classes with different responsibilities
- Prefer end-to-end verification; if blocked, say what's missing.
- If a cleaner solution is possible, but requires a breaking change, ask first.
- Use `/tmp` liberally for scratch work: build throwaway tools, reproduce bugs, prototype ideas, and stage temporary test inputs there when it helps you move faster.
- Keep `/tmp` artifacts temporary: do not treat them as source of truth, and only copy results back into the project when they are intentional and reviewed.
- Before handoff, run the full checks suite (lint/typecheck/tests/docs).

### Code Documentation
- Project-specific instructions overrule the following documentation instructions.
- SSOT: Always only document behaviour in a single place
  * Applies to any kind of documentation: project docs, code comments, READMEs, developer docs, etc.
  * If multiple places benefit from the same documentation -> link/refer to SSOT
  * If you notice duplicated information -> immediately dedup
  * Exception: Small chunks of information that are extremly unlikely to ever change
- If you notice outdated documentation or code comments, immediately update.
- Document every module and named definition you add or change: functions, methods, classes, enums, dataclasses/structs, protocols, packages, and other public or internal code surfaces. Do not leave new code undocumented.
- Document public APIs/surfaces in detail. Explain purpose, parameters, return values, invariants, errors, side effects, and important usage constraints; include examples when helpful.
- If you disable lint/checks/etc., add the reason inline at the disable site (in code/config).

### Git
- Default to read-only commands first: `git status`, `git diff`, `git log`.
- Only run write operations when the user asks (`git add`, `git commit`, `git commit --amend`, `git push`, `git merge`, ...).
- Never run destructive/irreversible commands unless the user explicitly requests them (`git reset --hard`, `git clean`, `git restore`, `rm`, ...).
- If the user types a command (e.g., "pull and push"), treat that as consent for that command.
- If asked to create a PR, always create a new PR, don't push to an existing one.
- If asked to create a PR and no explicit target branch is mentioned, PR to main.
- When in the process of creating a PR, if you make ANY changes to the files before PR
  (e.g. to pass tests/linter), don't create the PR and report the changes to the user instead.
