# Tools in this project

Five tools are set up for Claude here. At the start of a session that needs them, run
`bash scripts/setup-tools.sh` (quick tools, under a minute; already-installed tools are skipped).
OpenMontage is heavier, install it on demand with `bash scripts/setup-tools.sh openmontage`.
uv tools land in `~/.local/bin`; add it to PATH if a command is not found.

| Tool | What it does | How to use |
|---|---|---|
| yt-dlp | download video/audio and subtitles from many sites | `yt-dlp <url>` |
| watch skill (claude-video) | turns a video (URL or file) into timestamped frames + transcript | `.claude/skills/watch` / `python3 .claude/skills/watch/scripts/watch.py <url-or-file>` |
| earshot | makes sound effects from words, describes sound files | `earshot make "a soft success sound" -o out.wav`; skills `earshot`, `real-sound` |
| Agent Reach | read-only search/read on GitHub, YouTube, Reddit, X, Bilibili, V2EX, web... | `agent-reach channels`, `agent-reach read <url>`; skill `agent-reach` |
| OpenMontage | full video production (script → assets → render) | skill `openmontage`; lives in `~/OpenMontage` |

Notes
- Never install `agent-reach` or `earshot` from PyPI: those names belong to other projects.
- In the cloud container YouTube (and some other sites) may be blocked by the network policy; yt-dlp, watch and
  Agent Reach's YouTube channel then fail with "403 Forbidden (agent proxy)". Local files still work.
- Ask the user before adding any API key (Gemini for watch, Groq/OpenAI for transcription, OpenMontage providers).
