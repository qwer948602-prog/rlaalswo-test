# Tools in this project

Five tools are set up for Claude here. At the start of a session that needs them, run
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
| OpenMontage | full video production (script → assets → render) | skill `openmontage`; lives in `~/OpenMontage` |

Notes
- Never install `agent-reach` or `earshot` from PyPI: those names belong to other projects.
- In the cloud container YouTube (and some other sites) may be blocked by the network policy; yt-dlp, watch and
  Agent Reach's YouTube channel then fail with "403 Forbidden (agent proxy)". Local files still work.
- watch without captions: local WhisperX `small` model, about 20-30 s per minute of audio on CPU. For better Korean set
  `WATCH_WHISPERX_MODEL=medium` in `~/.config/watch/.env` (slower). It uses `WATCH_WHISPERX_VAD=pyannote` because
  the default silero VAD is fetched from GitHub at run time, which the cloud container cannot reach.
- YouTube may answer "Sign in to confirm you're not a bot" from cloud IPs; then only a cookies file helps.
- Ask the user before adding any API key (Gemini for watch, Groq/OpenAI for transcription, OpenMontage providers).
