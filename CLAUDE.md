# Tools in this project

Eight tools are set up for Claude here. At the start of a session that needs them, run
`bash scripts/setup-tools.sh` (quick tools; already-installed tools are skipped; the first run takes a few
minutes because it downloads local speech-to-text, about 2 GB).
OpenMontage is heavier, install it on demand with `bash scripts/setup-tools.sh openmontage`.
uv tools land in `~/.local/bin`; add it to PATH if a command is not found.

| Tool | What it does | How to use |
|---|---|---|
| yt-dlp | download video/audio and subtitles from many sites | `yt-dlp <url>` |
| watch skill (claude-video) | turns a video (URL or file) into timestamped frames + transcript; no captions → local WhisperX (free, Korean OK) | `.claude/skills/watch` / `python3 .claude/skills/watch/scripts/watch.py <url-or-file>` |
| earshot | makes sound effects from words, describes sound files | `earshot make "a soft success sound" -o out.wav`; skills `earshot`, `real-sound` |
| Agent Reach | read-only search/read on GitHub, YouTube, Reddit, X, Bilibili, V2EX, web... | `agent-reach channels`, `agent-reach read <url>`; skill `agent-reach` |
| graphify | turns a codebase into a queryable knowledge graph (code part local, no LLM) | `graphify update <dir>` then `graphify query/explain/callers/path ...` in that dir; skill `graphify` (`/graphify .`) |
| ponytail | "lazy senior dev" coding style and reviews: smallest change that fully solves the task | skills `ponytail`, `ponytail-review`, `ponytail-audit`, `ponytail-debt` (Markdown only, nothing to install) |
| craft-anything | studies shipped software (binaries, apps, websites, game files) with 330+ inspection tools; can have a coding agent rebuild a target | `craft-anything-cli triage <file>`, `craft-anything-cli commands`, `craft-anything-cli <tool> --help`; MCP: `craft-anything-cli mcp`; skill `craft-anything` |
| OpenMontage | full video production (script → assets → render) | skill `openmontage`; lives in `~/OpenMontage` |

Notes
- Never install `agent-reach` or `earshot` from PyPI: those names belong to other projects. graphify's PyPI name is `graphifyy`.
- graphify: docs/PDF/image extraction uses an LLM (the assistant's model or a key); code-only graphs need nothing.
- craft-anything: Clean room (default) reads nothing inside a target; `--deep` reads code and page source. `rebuild`
  runs a coding agent (Claude Code) with the user's sign-in; ask before using it. Only rebuild things the user owns or
  may copy: recreating someone else's site, app or game can infringe copyright. Its MCP server is not registered
  globally; use the CLI, or ask before running `craft-anything-cli setup`.
- ponytail's always-on hooks and status band (plugin install) are not set up; its skills are invoked on demand.
- In the cloud container YouTube (and some other sites) may be blocked by the network policy; yt-dlp, watch and
  Agent Reach's YouTube channel then fail with "403 Forbidden (agent proxy)". Local files still work.
- watch without captions: local WhisperX `small` model, about 20-30 s per minute of audio on CPU. For better Korean set
  `WATCH_WHISPERX_MODEL=medium` in `~/.config/watch/.env` (slower). It uses `WATCH_WHISPERX_VAD=pyannote` because
  the default silero VAD is fetched from GitHub at run time, which the cloud container cannot reach.
- YouTube may answer "Sign in to confirm you're not a bot" from cloud IPs; then only a cookies file helps.
- Ask the user before adding any API key (Gemini for watch, Groq/OpenAI for transcription, OpenMontage providers).

# Business knowledge
- `knowledge/business/` holds Claude's study notes from YouTube lectures on 경영·회계·재무·마케팅.
  Read its README.md first when a question is about business, accounting, finance or marketing.

# Freight 지입 knowledge
- `knowledge/trucking-jiip/` holds Claude's notes on Korean freight 지입제 (지입차주·지입사/운수사, 위수탁 계약, 번호판,
  사기 유형, 세금, 운수사 운영). Read its README.md first for 화물·지입 questions.

# Vehicle knowledge
- `knowledge/vehicle/volvo-xc90-2005-2.5t/` holds Claude's notes on the user's car (2005 Volvo XC90 2.5T, P2):
  specs, maintenance, known problems, OBD/VIDA diagnostics. Read its README.md first for car questions.
  Never write coding/configuration to the car's modules without the user's explicit go-ahead.
