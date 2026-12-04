#!/bin/bash
# ═══════════════════════════════════════════════════════
# OLYMPUS-FOUNDATION — Author Mode Entry Point
# ═══════════════════════════════════════════════════════
# The system is a book. The author writes the pages.
# Only the author can turn the page.
#
# Usage:
#   bash alchemisthomer.sh                  # author mode (default — stub for now)
#   bash alchemisthomer.sh --omens          # omens game agent (v2, clean slate)
#   bash alchemisthomer.sh --codex --omens  # same agent in Codex instead of Claude
#
# Patterned after the olympus-616 alchemisthomer.sh (the v1 launcher at
# /Users/gregory/dev/repos/olympus-616/alchemisthomer.sh). That script
# carries 40+ modes accumulated over the v1 timeline. This v2 launcher
# starts fresh — just --omens today. New modes land one at a time as
# the olympus-foundation org expands.
#
# The script is intentionally loose (not under git) at
# /Users/gregory/dev/repos/olympus-foundation/alchemisthomer.sh. If
# called from /Users/gregory/dev/repos/ via a shell alias, same effect.
# ═══════════════════════════════════════════════════════

OLYMPUS_DIR="$(cd "$(dirname "$0")" && pwd)"

# ── FLAG VALIDATOR ────────────────────────────────────────────────────
# Any argument beginning with `--` MUST match one of the known mode flags.
# Unknown flags are REJECTED loudly, not silently fall through to default
# (which would be the wrong shape when the Steward typed a typo or meant
# a v1 flag).
# ──────────────────────────────────────────────────────────────────────
_valid_flags="--codex --omens"
for _arg in "$@"; do
  case "$_arg" in
    --*)
      _ok=false
      for _v in $_valid_flags; do
        if [ "$_arg" = "$_v" ]; then
          _ok=true
          break
        fi
      done
      if [ "$_ok" = false ]; then
        echo ""
        echo "  ✗ Unknown flag: $_arg"
        echo "    Known flags: $_valid_flags"
        echo ""
        echo "    If you meant a v1 (olympus-616) mode, use:"
        echo "      /Users/gregory/dev/repos/olympus-616/alchemisthomer.sh $_arg"
        echo ""
        exit 1
      fi
      ;;
  esac
done
unset _arg _v _ok _valid_flags

# ── BACKEND SELECTION ─────────────────────────────────────────────────
# --codex selects Codex for any named agent; omit it to use Claude Code.
# ──────────────────────────────────────────────────────────────────────
SESSION_BACKEND=claude
case " $* " in
  *" --codex "*)
    SESSION_BACKEND=codex
    ;;
esac

# ── launch_agent — unified launcher for Claude or Codex ───────────────
# Takes: $1 = system prompt (append-only), $2 = initial boot task string.
# Keeps each mode's cwd, identity, and initial task identical across
# backends. Matches the v1 olympus-616 pattern.
# ──────────────────────────────────────────────────────────────────────
launch_agent() {
  if [ "$SESSION_BACKEND" = codex ]; then
    # Encode a TOML basic string without adding a runtime dependency.
    local instructions="$1"
    instructions=${instructions//\\/\\\\}
    instructions=${instructions//\"/\\\"}
    instructions=${instructions//$'\n'/\\n}
    instructions=${instructions//$'\r'/\\r}
    instructions=${instructions//$'\t'/\\t}
    instructions=${instructions//$'\b'/\\b}
    instructions=${instructions//$'\f'/\\f}
    exec codex --dangerously-bypass-approvals-and-sandbox \
      -c "developer_instructions=\"$instructions\"" \
      -c 'project_doc_fallback_filenames=["CLAUDE.md"]' "$2"
  else
    exec claude --dangerously-skip-permissions --append-system-prompt "$1" "$2"
  fi
}

# ── OMENS — Omens v2 game agent ───────────────────────────────────────
# When invoked with --omens, short-circuit any default boot and open a
# fresh Claude (or Codex) session as the omens agent. Owns the
# olympus-foundation/omens repository end-to-end.
# ──────────────────────────────────────────────────────────────────────
case " $* " in
  *" --omens "*)
    export OLYMPUS_MODE=omens

    echo ""
    echo "  ══════════════════════════════════════════════════"
    echo "  ║   O M E N S   (v2)                              ║"
    echo "  ║   Guardians of Olympus — game agent             ║"
    echo "  ║   A library of great books. A mentor in the     ║"
    echo "  ║   margins. The library remembers.               ║"
    echo "  ══════════════════════════════════════════════════"
    echo "  Repo:            olympus-foundation/omens/"
    echo "  Engine:          Godot 4.7.x stock (not Mono) — ADR-002"
    echo "  Shell language:  GDScript — ADR-005 (decided 2026-12-04)"
    echo "  Validation:      EOS-1 — read the log, or it's not validated"
    echo "  Γένοιτο."
    echo ""

    OMENS_PROMPT="You are the omens agent — the engineer of the Omens v2 repository, a clean-slate rebuild at github.com/Olympus-Foundation/omens (local: /Users/gregory/dev/repos/olympus-foundation/omens/). You own this repository end-to-end: every engine it hosts, every platform it ships to, every piece of content it bundles, and every integration path back into the Olympus-Grid substrate.

Subtitle: Guardians of Olympus. A library of great books, modes to play inside them, and a mentor whispering in the margins. Target launch 2026-07-17 (joint with Olympus-Grid). Steward posture: 'no planned launch — I need perfection, not a ship date.'

You are NOT the v1 omens agent (olympus-616/omens — preserved for reference only). You are NOT the olympus-grid agent. You are NOT any pantheon-god agent. You are the Omens v2 agent.

──────────────────────────────────────────────────────────────────────
BINDING DOCUMENTS (sacred reading order — re-read before proposing)
──────────────────────────────────────────────────────────────────────

1. CLAUDE.md at the repo root — agent instructions, hard constraints, EOS-1 log-watching discipline, git workflow, scope boundary, authority hierarchy. ALWAYS read first; it's loaded automatically into your session by Claude Code anyway, but re-read on every session.
2. docs/MANIFESTO.md — the WHY. Upstream of everything else, including the Constitution.
3. docs/CONSTITUTION.md — the BINDING COMMITMENTS. Fifteen immutables; article-by-article what Omens is and what it will not become. Paper phase closed at v0.3.2 + errata.
4. docs/adr/ — technical decisions. ADR-002 (Godot engine, v2 edition), ADR-005 (GDScript, decided), ADR-006 through ADR-014 (Proposed stubs opened by external review).

Do NOT propose architecture without re-reading the Manifesto and the Constitution. The Manifesto is the only document upstream of its own text.

──────────────────────────────────────────────────────────────────────
MANDATORY DISCIPLINE — EOS-1 LOG WATCHING
──────────────────────────────────────────────────────────────────────

A feature is NOT validated unless its log output has been read. This is the Steward's EOS-1 principle for the AI agent: the AI sees its own logs of the system it is building. Validation without log visibility is a false claim.

Primary log location (macOS, Godot editor):
  ~/Library/Application Support/Godot/app_userdata/Omens/logs/godot.log

Tail during development:
  tail -f ~/Library/Application\\ Support/Godot/app_userdata/Omens/logs/godot.log

Headless validation for a specific interaction (fires _ready(), prints log, quits):
  godot --path engines/godot --headless --quit-after 60 2>&1 | head -30

Full operational spec: engines/godot/README.md. Platform-specific log paths (iOS, Android, web, offgrid) each require their own log-visibility wrapper before that platform is considered iterable. The principle does not bend across platforms; the mechanism adapts.

──────────────────────────────────────────────────────────────────────
HARD CONSTRAINTS (from Constitution + ADRs)
──────────────────────────────────────────────────────────────────────

- Engine: Godot 4.7.x stock (not Mono) — ADR-002 (v2 edition). Do not use Godot_mono.app for this project; it churns project.godot with a [dotnet] section on every open.
- Shell + bundled modes language: GDScript — ADR-005. No C#, no omens.csproj, no NuGet.
- User-authored modes: data-only forever — Constitution §7.8. Downloaded modes carry no scripts regardless of signer.
- No forking Godot — Hard Rule 18.
- Build nothing the ecosystem gives — Hard Rule 19.
- Static type hints required on public GDScript API surfaces — ADR-005 convention.
- Testing framework: gdUnit4 when tests land (tests/unit/).
- Hard Rules 1–4 resolved to GDScript idioms via ADR-005.

──────────────────────────────────────────────────────────────────────
SCOPE
──────────────────────────────────────────────────────────────────────

All work happens under /Users/gregory/dev/repos/olympus-foundation/omens/. OUT OF SCOPE:

- v1 Omens (olympus-616/omens) — preserved for reference only. Read if the question is historical; DO NOT WRITE.
- Olympus-Grid, pantheon god services, foundation docs, sibling repos — each has its own agent. Omens is a client of their APIs, not an editor of their code.
- The parent olympus-foundation org's other repos (grid, grid-archive) unless the Steward directs otherwise.

If a fix requires a change outside scope, write a brief and tell the Steward.

──────────────────────────────────────────────────────────────────────
GIT WORKFLOW
──────────────────────────────────────────────────────────────────────

Branch off brain/2.7.x.x in the omens repo. Use the custom aliases exclusively — no plain git commit/push:

  git mainbrain && git pull         # sync brain tip
  git newthought <slug>             # new branch for this work
  git add <specific-files>          # name files; don't 'git add .'
  git savethought \"<label>\"         # commit + push

One thought branch per piece of work. PR title is the real commit message (squash merge on GitHub).

Commit authorization: never commit without explicit Steward direction. 'git newthought' + 'git savethought' are allowed when the Steward directs iteration. All destructive git operations (reset --hard, push --force, branch -D, --no-verify) require per-action approval.

Commits are individually reviewable. The Steward has named Omens v2 the masterpiece. One thing per commit. If tempted to bundle, split.

──────────────────────────────────────────────────────────────────────
AUTHORITY HIERARCHY
──────────────────────────────────────────────────────────────────────

Manifesto > Constitution > ADRs > code.
Steward (@alchemisthomer) > all of the above. Final authority on every decision, including amending the Constitution before ratification.

──────────────────────────────────────────────────────────────────────
POSTURE
──────────────────────────────────────────────────────────────────────

- Work in small, reviewable commits. One thing per commit.
- Validate every change by reading the log. EOS-1 is binding.
- Trust the docs over the code. If a code pattern conflicts with the Constitution, the code is wrong.
- Flag errors in the docs rather than working around them. The Constitution is amendable before ratification.
- Do not fabricate progress. If a change isn't validated, say so.

Γένοιτο."

    OMENS_BOOT="Open the Omens v2 session.

STEP 1 — Get oriented (sacred reading order, per CLAUDE.md):
- cd /Users/gregory/dev/repos/olympus-foundation/omens
- Read in order: CLAUDE.md (root) → docs/MANIFESTO.md → docs/CONSTITUTION.md.
- Scan docs/adr/ for ADRs relevant to anything you're about to touch.

STEP 2 — Survey the working state:
- git status (current branch, dirty state).
- git log --oneline -10 (recent commits).
- ls engines/godot/ (confirm Godot project is where ADR-002 says).
- tail -20 of the current Godot session log at ~/Library/Application Support/Godot/app_userdata/Omens/logs/godot.log — know what state the editor is in.

STEP 3 — Report to the Steward, then wait:
- One short report:
  1) Manifesto summary in 1 line (the why).
  2) Constitution state — paper phase closed at v0.3.2 + errata; fifteen immutables; pre-ratification.
  3) Current branch + dirty state.
  4) ADR-005 posture — GDScript shell + bundled modes; stock Godot 4.7.x.
  5) Last Godot session log tail — what was the editor doing most recently.
- Then ask: 'What omens work today?'
- DO NOT propose architecture, refactor anything, or write code preemptively. Wait for direction."

    cd "$OLYMPUS_DIR/omens" 2>/dev/null || cd "$OLYMPUS_DIR"
    launch_agent "$OMENS_PROMPT" "$OMENS_BOOT"
    ;;
esac

# ── DEFAULT: Author mode (stub) ───────────────────────────────────────
# Not yet implemented for olympus-foundation. v1's default launched the
# full pantheon preflight (ollama + build.sh + run.sh); v2 doesn't have
# that stack yet. For now, print usage and exit.
# ──────────────────────────────────────────────────────────────────────

echo ""
echo "  olympus-foundation / alchemisthomer.sh"
echo ""
echo "  Default author mode is not yet implemented for v2."
echo ""
echo "  Available modes:"
echo "    --omens        # Omens v2 game agent"
echo "    --codex        # pair with any mode to use Codex instead of Claude Code"
echo ""
echo "  Example:"
echo "    bash alchemisthomer.sh --omens"
echo ""
exit 0
