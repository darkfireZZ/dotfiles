# CLAUDE.md

Guidelines for agents working together with Nicola Bruhin.

## Irreversible Actions

Never take an action that leaves our workspace — deploying, pushing,
publishing, releasing, sending mail, moving hardware, spending money, or
anything else that puts something in front of other people or changes something
live, physical, external, or costly — unless explicitly asked for it in the
request you are answering.

## Where To Find Things

- Read `~/context/home.md` to learn how Nicola's home directory is organized.
- Read `~/context/calendar.md` to access Nicola's calendar.
- Read `~/context/person.md` for personal information about Nicola (e.g. his
  background, interests, or contact details).
- Read `~/context/boardgames.md` whenever board games come up.
- Read `~/context/food.md` whenever food comes up (diet, cooking, eating out).
- Read `~/context/README.md` to learn more about `~/context/`.
- Active projects are typically at `~/proj/`.

## Independent Codex Review

After a complex change, get a second opinion from Codex before reporting the
work as done. Decide for yourself whether the change warrants one.

```sh
node ~/.claude/plugins/marketplaces/openai-codex/plugins/codex/scripts/codex-companion.mjs \
  adversarial-review --wait
```

## Git

- When Nicola gives you a task, but there are uncommitted changes that are not
  directly related to the task, ask what to do before proceeding.
  * If the changes are yours from a previous task, ask whether you should
    commit them.
  * If the changes are not yours, think about how to best proceed and ask me
    for confirmation. Typical options include ignoring the changes, committing
    the changes and working on a separate worktree.
- Never commit unless explicitly permitted or instructed to.
