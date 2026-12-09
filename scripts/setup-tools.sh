#!/usr/bin/env bash
# Installs the five tools this project uses so Claude can run them:
#   yt-dlp, earshot, graphify, craft-anything, Agent Reach, the watch skill (claude-video), OpenMontage.
# ponytail needs no install: its skills are plain Markdown in .claude/skills/ponytail*.
# Sources: the zips in /mnt/project-files (project threads), else upstream GitHub.
#
# Usage:
#   bash scripts/setup-tools.sh            # quick tools (yt-dlp, earshot, agent-reach, watch + local whisperx)
#   bash scripts/setup-tools.sh all        # quick tools + OpenMontage (~3-5 min, npm + pip)
#   bash scripts/setup-tools.sh openmontage
#   bash scripts/setup-tools.sh whisperx  # local speech-to-text for watch (also part of quick and all)
# Safe to run again: anything already installed is skipped.
set -uo pipefail

WHAT="${1:-quick}"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PF="/mnt/project-files"
SRC="${TOOLS_SRC_DIR:-$HOME/.cache/project-tools/src}"
OM_DIR="${OPENMONTAGE_DIR:-$HOME/OpenMontage}"
export PATH="$HOME/.local/bin:$PATH"
mkdir -p "$SRC"

log() { echo "[setup-tools] $*"; }

need_uv() {
  command -v uv >/dev/null 2>&1 && return 0
  log "installing uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh >/dev/null 2>&1
  command -v uv >/dev/null 2>&1
}

# unzip_src <zip name> <top folder>  -> prints the unpacked folder, or nothing
unzip_src() {
  local zip="$1" top="$2" z=""
  for c in "$PF/$zip" "$PF/tools/$zip"; do [ -f "$c" ] && z="$c" && break; done
  [ -z "$z" ] && return 0
  if [ ! -d "$SRC/$top" ]; then unzip -q -o "$z" -d "$SRC" -x '*/.git/*' >/dev/null 2>&1 || return 0; fi
  [ -d "$SRC/$top" ] && echo "$SRC/$top"
}

install_ytdlp() {
  command -v yt-dlp >/dev/null 2>&1 && { log "yt-dlp ok"; return; }
  local s; s="$(unzip_src yt-dlp-master.zip yt-dlp-master)"
  uv tool install --force "${s:-yt-dlp}" >/dev/null 2>&1 && log "yt-dlp installed" || log "yt-dlp FAILED"
}

install_earshot() {
  command -v earshot >/dev/null 2>&1 && { log "earshot ok"; return; }
  local s; s="$(unzip_src earshot-main.zip earshot-main)"
  uv tool install --force "${s:-earshot @ git+https://github.com/Leonxlnx/earshot}" >/dev/null 2>&1 \
    && log "earshot installed" || log "earshot FAILED"
}

install_graphify() {
  # Code -> knowledge graph (tree-sitter, local, no LLM for code). The skill is committed at .claude/skills/graphify.
  command -v graphify >/dev/null 2>&1 && { log "graphify ok"; return; }
  local s; s="$(unzip_src graphify-8.zip graphify-8)"
  uv tool install --force "${s:-graphifyy}" >/dev/null 2>&1 && log "graphify installed" || log "graphify FAILED"
}

install_craft_anything() {
  # Reverse-engineering / rebuild workbench (Rust CLI + MCP server). Skill committed at .claude/skills/craft-anything.
  export PATH="$HOME/.cargo/bin:$PATH"
  command -v craft-anything-cli >/dev/null 2>&1 && { log "craft-anything ok"; return; }
  local bin="$PF/tools/craft-anything-cli-linux-x86_64"
  mkdir -p "$HOME/.cargo/bin"
  if [ -f "$bin" ] && cp "$bin" "$HOME/.cargo/bin/craft-anything-cli" && chmod +x "$HOME/.cargo/bin/craft-anything-cli" \
     && craft-anything-cli --version >/dev/null 2>&1; then
    log "craft-anything installed (prebuilt)"; return
  fi
  rm -f "$HOME/.cargo/bin/craft-anything-cli"
  command -v cargo >/dev/null 2>&1 || { log "craft-anything FAILED (needs Rust 1.97+)"; return; }
  log "craft-anything: building from source (about 10 minutes)"
  cargo install --locked --git https://github.com/storytold/craft-anything craft-anything-cli \
    >/tmp/craft-anything-build.log 2>&1 && log "craft-anything installed" \
    || log "craft-anything FAILED, see /tmp/craft-anything-build.log"
}

install_agent_reach() {
  if ! command -v agent-reach >/dev/null 2>&1; then
    # Never from PyPI: the PyPI package with this name is a different project.
    local s; s="$(unzip_src Agent-Reach-main.zip Agent-Reach-main)"
    uv tool install --force "${s:-https://github.com/Panniantong/Agent-Reach/releases/latest/download/agent-reach.zip}" \
      >/dev/null 2>&1 || { log "agent-reach FAILED"; return; }
  fi
  [ -e "$HOME/.claude/skills/agent-reach" ] || timeout 300 agent-reach setup >/dev/null 2>&1
  log "agent-reach ok"
}

setup_watch() {
  # The skill itself is committed at .claude/skills/watch; this writes its config (local engine).
  local setup="$REPO_DIR/.claude/skills/watch/scripts/setup.py" envf="$HOME/.config/watch/.env"
  if [ ! -f "$envf" ]; then
    python3 "$setup" --engine local --backend none --detail balanced >/dev/null 2>&1 \
      && log "watch configured" || { log "watch setup FAILED"; return; }
  fi
  log "watch ok"
}

install_whisperx() {
  # Free local speech-to-text for videos without captions (Korean included), no API key.
  # ~2 GB download, a few minutes. pyannote VAD ships inside whisperx; silero needs GitHub via torch.hub.
  local setup="$REPO_DIR/.claude/skills/watch/scripts/setup.py" envf="$HOME/.config/watch/.env"
  [ -f "$envf" ] || setup_watch
  grep -q '^WATCH_WHISPERX_VAD=' "$envf" 2>/dev/null || echo 'WATCH_WHISPERX_VAD=pyannote' >> "$envf"
  if [ -f "$HOME/.cache/watch/whisperx-venv/.deps-ok" ] && grep -qE '^WATCH_WHISPER_BACKEND="?whisperx' "$envf"; then
    log "whisperx ok"; return
  fi
  log "whisperx: installing local speech-to-text (a few minutes)"
  python3 "$setup" --backend whisperx --detail balanced >/tmp/watch-whisperx-setup.log 2>&1 \
    && log "whisperx installed" || log "whisperx FAILED, see /tmp/watch-whisperx-setup.log"
}

install_openmontage() {
  if [ ! -d "$OM_DIR" ]; then
    local s; s="$(unzip_src OpenMontage-main.zip OpenMontage-main)"
    if [ -n "$s" ]; then cp -r "$s" "$OM_DIR"; else git clone --depth 1 https://github.com/calesthio/OpenMontage.git "$OM_DIR" >/dev/null 2>&1; fi
  fi
  [ -d "$OM_DIR" ] || { log "OpenMontage FAILED (no source)"; return; }
  # Remotion downloads its own Chrome from a host that may be blocked; let it use a local one instead.
  cat > "$OM_DIR/remotion-composer/remotion.config.ts" <<'EOF'
import { Config } from "@remotion/cli/config";
if (process.env.REMOTION_BROWSER_EXECUTABLE) {
  Config.setBrowserExecutable(process.env.REMOTION_BROWSER_EXECUTABLE);
}
EOF
  if [ ! -x "$OM_DIR/.venv/bin/python" ] || [ ! -d "$OM_DIR/remotion-composer/node_modules" ]; then
    log "OpenMontage: make setup (a few minutes)"
    (cd "$OM_DIR" && make setup >/tmp/openmontage-setup.log 2>&1) && log "OpenMontage installed" \
      || log "OpenMontage setup FAILED, see /tmp/openmontage-setup.log"
  else
    log "OpenMontage ok"
  fi
}

need_uv || { log "uv missing and could not be installed"; exit 0; }
case "$WHAT" in
  openmontage) install_openmontage ;;
  whisperx) install_whisperx ;;
  all) install_ytdlp; install_earshot; install_graphify; install_craft_anything; install_agent_reach; setup_watch; install_whisperx; install_openmontage ;;
  *) install_ytdlp; install_earshot; install_graphify; install_craft_anything; install_agent_reach; setup_watch; install_whisperx ;;
esac
exit 0
