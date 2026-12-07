# my-claude-statusline: a Claude Code statusline in one bash script

my-claude-statusline is a [Claude Code](https://code.claude.com/docs/en/statusline) statusline written as one bash script ([statusline.sh](statusline.sh), about 130 lines) that needs only bash and jq, with git optional. It shows the git branch with clean/dirty state and ahead/behind counts, context window usage such as 84k/1M, your 5-hour and 7-day rate limits with the time until each resets, and the model with its effort level.

![Claude Code statusline showing project, git branch, context window usage, a 5-hour/7-day rate-limit bar, model and effort](preview.png)

```text
my-app | main ✓ ↑1 ↓2 | 84k/1M | 2h23m 64% ▀▀▀▀▀░░░ 24% Thu 10PM | Opus 5.5 xhigh | 🤖 reviewer | Explanatory | 💾 95%
```

## What it shows

| Segment | Example | Shown when |
|---|---|---|
| Project | `my-app` | Always |
| Git | `main ✓ ↑1 ↓2` | Inside a git repo: `✓` clean or `✗` dirty, commits ahead `↑` and behind `↓` upstream |
| Context window | `84k/1M` | Once Claude Code reports usage |
| Rate limits | `2h23m 64% ▀▀▀▀▀░░░ 24% Thu 10PM` | Claude Pro, Max and Ultra plans, after the first response |
| Model and effort | `Opus 5.5 xhigh` | Always; effort when the model supports it |
| Agent | `🤖 reviewer` | Running as an agent other than the default |
| Output style | `Explanatory` | A style other than the default is set |
| Prompt cache hit ratio | `💾 95%` | After the first response |

Context and rate limits are green, yellow from 50% and red from 80%.

## 5-hour and 7-day limits in one bar

The rate-limit segment draws both windows in one 8-cell bar with the half block `▀`: the top half of each cell is the 5-hour window and the bottom half the 7-day window, each colored by its own usage. The 5-hour usage and its reset time sit left of the bar, the 7-day usage and its reset time right of it. A reset less than a day away shows as a countdown (`2h23m`), a later one as weekday and hour (`Thu 10PM`). When Claude Code reports only one window, the segment draws a single bar for it.

## Install

Needs bash and jq; git is optional. No Node, npm or Python. Works with Claude Code 2.1.337 on macOS's default bash 3.2; on Linux it uses GNU `date` for reset times. The script makes no network calls and writes no files.

**Option 1: paste this into Claude Code:**

```
Install statusline: download https://raw.githubusercontent.com/nguyentran4896/my-claude-statusline/main/statusline.sh to ~/.claude/statusline.sh, make it executable, and configure ~/.claude/settings.json to use it
```

**Option 2: install by hand:**

```bash
curl -o ~/.claude/statusline.sh \
  https://raw.githubusercontent.com/nguyentran4896/my-claude-statusline/main/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then add to `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh"
  }
}
```

To pin a version, replace `main` in the URL with a [release](https://github.com/nguyentran4896/my-claude-statusline/releases) tag such as `v1.0.0`.

## How it compares

| Project | Language | Install | Rate limits |
|---|---|---|---|
| **my-claude-statusline** | Bash | Download one file | 5-hour and 7-day in one stacked bar, with reset times |
| [claude-hud](https://github.com/jarrodwatts/claude-hud) | JavaScript | Claude Code plugin | Usage bar with reset countdown |
| [ccstatusline](https://github.com/sirmalloc/ccstatusline) | TypeScript | `npx` or `bunx` | 5-hour and weekly widgets |
| [CCometixLine](https://github.com/Haleclipse/CCometixLine) | Rust | `npm` or `cargo` | 5-hour and weekly, with pace |
| [claude-statusline](https://github.com/nilbuild/claude-statusline) | Bash | `npx` | Fetched with `curl` |
| [claude-powerline](https://github.com/Owloops/claude-powerline) | TypeScript | Plugin or `npx` | 5-hour and weekly segments |
| [claude-pace](https://github.com/Astro-Han/claude-pace) | Bash | Plugin, `npx` or one script | 5-hour and 7-day, with pace |
| [claude-code-statusline](https://github.com/kcchien/claude-code-statusline) | Bash | `git clone` and `install.sh` | 5-hour and 7-day |

From each project's README, December 2026. Claude Code's built-in `/statusline` command can also write a script for you from a description.

## FAQ

### How do I show my 5-hour and weekly usage limits in the Claude Code status line?

[Install](#install) this script. It shows your 5-hour and 7-day usage percent in one bar, with the time until each window resets.

### How do I see when my Claude Code usage limit resets?

Each usage percent has its reset time next to it: a countdown when the reset is less than a day away, otherwise the weekday and hour.

### Why are rate limits missing from my status line?

Claude Code sends rate-limit data only for claude.ai Pro, Max and Ultra subscribers, and only after the first API response in a session ([docs](https://code.claude.com/docs/en/statusline#available-data)). Until then the segment is left out.

### Is there a Claude Code status line that doesn't need Node or npm?

Yes. This one needs only bash and jq. You download one file; there is nothing to build or install.

### How do I set up a custom statusLine in settings.json?

Set `statusLine` to `{"type": "command", "command": "~/.claude/statusline.sh"}` in `~/.claude/settings.json`. Claude Code pipes session data as JSON to the script and shows what it prints. See [Install](#install).

## Customize

- **Color thresholds** (50% and 80%): `level()` near the top of the script
- **Segment order**: the `add` calls at the bottom; delete a line to drop a segment
- **More fields**: everything Claude Code sends is listed in the [statusline docs](https://code.claude.com/docs/en/statusline#available-data)

## License

[MIT](LICENSE)
