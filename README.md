# Claude Code Statusline

Information-dense statusline for [Claude Code](https://claude.com/claude-code): git state, context usage, rate limits, model and more, in one bash script.

## Preview

![Statusline Preview](preview.png)

## Features

Segments with nothing to show are left out.

- **Project** — name of the project directory
- **Git** — branch, clean `✓` / dirty `✗`, commits ahead `↑` and behind `↓` upstream
- **Context** — tokens in the context window / window size, colored by percent used
- **Rate limits** — 5-hour usage on the left, 7-day on the right, each with the time until it resets. One stacked bar shows both: the top half of each cell is the 5-hour window, the bottom half the 7-day window. When only one window is reported, it is a single bar.
- **Model** — model name and effort level
- **Agent** — shown when running as an agent other than the default
- **Output style** — shown when not the default
- **Prompt cache** — cache hit ratio

Colors go green → yellow (from 50%) → red (from 80%).

## Requirements

- [Claude Code](https://code.claude.com/docs/en/statusline)
- `jq`
- `git` (optional; the git segment is skipped outside a repo)

## Install

**Option 1: paste this into Claude Code:**

```
Install statusline: download https://raw.githubusercontent.com/nguyentran4896/my-claude-statusline/main/statusline.sh to ~/.claude/statusline.sh, make it executable, and configure ~/.claude/settings.json to use it
```

**Option 2: manual install:**

```bash
curl -o ~/.claude/statusline.sh \
  https://raw.githubusercontent.com/nguyentran4896/my-claude-statusline/main/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then add to your `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh"
  }
}
```

## Customize

- **Color thresholds** — `level()` near the top of the script
- **Segment order** — the `add` calls at the bottom; remove a line to drop a segment
- **Input fields** — see the [statusline docs](https://code.claude.com/docs/en/statusline#available-data)
