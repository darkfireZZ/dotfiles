---
name: gpt-image-bridge
description: Use when the user asks for an image, mockup, logo, avatar, hero image, illustration, diagram, visual reference, or any generated picture, or when a design skill needs an image produced. Bridges to OpenAI's image generation through the codex CLI using a ChatGPT subscription — no API key.
---

# gpt-image-bridge

Generates an image by shelling out to the `codex` CLI and the
`image_generation` tool built into it. Which image model that tool reaches is
the backend's decision — the CLI takes no model argument for it — so a newer
one arrives here by being deployed rather than by an edit. Codex authenticates
with a ChatGPT subscription, so no API key is involved.

**If your agent already has a native image generation tool, use that instead.**
This skill exists for agents that have none; inside Codex itself it is dead
weight, since `image_generation` is a built-in tool there.

## When to use

Any time the user wants an image produced: "generate a hero image for…",
"make me a mockup of…", "I need an avatar / logo / illustration / diagram
of…", "show me what X would look like". Also when a design-taste skill is
driving an image-first workflow and needs an image generated.

Do **not** use it for:

- Small programmatic PNGs — 1px dots, solid-colour placeholders, charts.
  Write those directly with a few lines of Python.
- Editing an existing image pixel-by-pixel.

## How to call it

```bash
gpt-image "<prompt>" <absolute-output-path.png> [--size WxH]
```

The command is on `PATH`; do not hardcode a path to it.

- **Prompt** should be dense and art-directed: composition, lighting,
  camera/lens, mood, style reference. Terse prompts produce generic output.
- **Output path** must be absolute. `/tmp/` for throwaways, a project-local
  directory for kept assets.
- **Size is optional.** Omitted, the model picks its own dimensions. Pass
  `--size` only when the user specifies one or the layout demands a particular
  aspect ratio.
- **It is slow.** Calls routinely take 4–6 minutes, because codex reasons
  before it calls the image tool; exact latency tracks the local codex
  `reasoning_effort` setting. Give the call your shell tool's maximum timeout,
  or background it and poll.
- On success the wrapper prints the absolute output path to stdout. On failure
  it prints a tail of the codex log to stderr and exits nonzero.

Read the PNG back into context afterwards, so you can look at what you got
before building on it.

## How it works

The wrapper hands codex a private `mktemp` workdir and runs it under
`-s workspace-write`, so codex can only write inside that directory. It is told
to save `out.png` there, and the wrapper does the final copy itself. Codex never
sees the real output path, so sandbox denials and Windows/POSIX path mismatches
cannot happen, and an existing output file is overwritten only once a new image
actually exists.

Note what this delegates: a non-interactive agent with auto-approved shell
access, confined to that temp directory, on every call.

## Prerequisites

- `codex` CLI installed and `codex login status` reporting a ChatGPT login.
- `image_generation` enabled — on by default; check with
  `codex features list | grep image_generation`.

## Cost

No OpenAI API spend — calls consume the ChatGPT plan's quota rather than billed
credits. That quota is finite, so don't burn it on throwaways.

## Origin

Vendored from [oakplank/gpt-image-bridge](https://github.com/oakplank/gpt-image-bridge)
at commit `87f4945`, by Jacob (oakplank), MIT licensed. Thanks to them for
working out the sandbox-and-copy trick that makes this reliable.

`LICENSE` in this directory carries Jacob's original notice plus a second
copyright line for the local changes below; the terms are unchanged.

Local changes:

- Invoke the wrapper by name instead of by an absolute path under one specific
  agent's config directory, so the skill works in any agent.
- Write the codex log inside the private workdir rather than beside it, and
  publish the finished image by staging and renaming rather than copying onto
  the output path. Both close symlink races in a shared `/tmp`; the rationale
  sits at the `log=` assignment and the `staged=` assignment in
  `bin/gpt-image`.
- Point at the agent's own native image tool where it has one.
- Name neither the command nor the prompt after a model version, as upstream's
  `gpt-image-2` does. Which model the tool reaches is not something a caller
  can choose, so a version in the name stated something this script does not
  decide, and dated it the first time OpenAI shipped a new one.
