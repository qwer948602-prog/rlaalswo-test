---
name: openmontage
description: Make a video with OpenMontage (script, assets, edit, Remotion/HyperFrames render) from a request in words or a reference video. Use when the user asks to make, edit or render a video, explainer, reel, short or trailer.
---

# OpenMontage

OpenMontage is an agent-driven video production studio (AGPL-3.0, github.com/calesthio/OpenMontage).
It lives outside this repo, at `$HOME/OpenMontage` (or `$OPENMONTAGE_DIR`).

## Make sure it is installed

```bash
[ -x "$HOME/OpenMontage/.venv/bin/python" ] || bash <repo>/scripts/setup-tools.sh openmontage
```

## Before doing anything

Read `$HOME/OpenMontage/AGENT_GUIDE.md` first and follow its routing rules; its `skills/` folder and
`pipeline_defs/` hold the detailed instructions. Use `$HOME/OpenMontage/.venv/bin/python` as the interpreter.

## Rendering in the cloud container

Remotion's own Chrome download host is blocked there. Export this before any render:

```bash
export REMOTION_BROWSER_EXECUTABLE=/opt/pw-browsers/chromium_headless_shell-1243/chrome-headless-shell-linux64/chrome-headless-shell
```

(If that path moved: `find /opt/pw-browsers -name chrome-headless-shell -type f`.)

Zero-key check: `cd ~/OpenMontage && .venv/bin/python render_demo.py code-to-screen`.
Which providers work with the current keys: `make preflight`. API keys go in `~/OpenMontage/.env`;
ask the user before adding any key.
