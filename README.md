# iterm-md-preview

Rendered Markdown preview in an **iTerm2 split pane** — with Mermaid diagrams, live reload, and a Claude Code hook that opens the preview whenever Claude writes a `.md` file.

```
┌──────────────────────────────┬──────────────────────────────┐
│ $ claude                     │  docs/design.md              │
│ > write the design doc       │                              │
│ ● Write(docs/design.md)      │  # Design                    │
│                              │  ┌────────┐    ┌────────┐    │
│                              │  │ Client │───▶│  API   │    │
│                              │  └────────┘    └────────┘    │
│                              │  [q] quit  [r] reload        │
└──────────────────────────────┴──────────────────────────────┘
```

## Screenshots

![Split-pane preview](docs/screenshots/split-pane.png)

![Code blocks, quotes and lists](docs/screenshots/code-and-risks.png)

![Split-pane preview, dark mode](docs/screenshots/split-pane-dark.png)

![Code blocks, quotes and lists, dark mode](docs/screenshots/code-and-risks-dark.png)

Try it yourself: `mdpreview examples/showcase.md`

## Features

- **Split-pane preview** in iTerm2, rendered by [mdcat](https://github.com/swsnr/mdcat) with inline images.
- **Mermaid diagrams** rendered to PNG via [mermaid-cli](https://github.com/mermaid-js/mermaid-cli), cached per diagram so text-only edits are instant. A broken diagram shows its parse error without breaking the rest of the document.
- **Live reload** with debounce — rapid successive writes render once.
- **One pane per session** — each iTerm2 session (e.g. each Claude Code tab) gets its own preview pane next to it; the pane is reused, never duplicated.
- **Light/dark aware** — follows macOS appearance for both text and diagrams.
- **Claude Code hook** — auto-opens the preview when Claude `Write`s or `Edit`s a Markdown file.
- **Cmd+click** on `.md` paths (iTerm2 Semantic History) and **Finder double-click** (optional `MD Preview.app` default handler).

## Requirements

- macOS, [iTerm2](https://iterm2.com) 3.5+
- [Homebrew](https://brew.sh), Node.js / npm
- Installed automatically: `mdcat`, `duti`, `jq`, `@mermaid-js/mermaid-cli`

## Install

```bash
git clone https://github.com/mungkiice/iterm-md-preview.git
cd iterm-md-preview
./install.sh
```

Options:

| Flag | Effect |
|------|--------|
| `--no-deps` | Skip brew/npm dependency installs |
| `--no-hook` | Skip the Claude Code hook |
| `--no-app` | Skip building `MD Preview.app` / changing the default `.md` handler |

`PREFIX` (default `~/.local/bin`) and `CLAUDE_CONFIG_DIR` (default `~/.claude`) can be overridden. The installer backs up `settings.json` before adding the hook.

### Cmd+click in iTerm2

iTerm2 → Settings → Profiles → *your profile* → Advanced → **Semantic History** → **Run command…**:

```
~/.local/bin/mdpreview \1 \5
```

Non-Markdown files fall through to `open`, same as iTerm2's default.

> Clickable paths printed by Claude Code are OSC 8 hyperlinks, which iTerm2 opens with the macOS default app rather than Semantic History. Installing `MD Preview.app` (default) covers those too.

## Usage

```bash
mdpreview README.md
```

In the preview pane: `q` quit, `r` reload.

Disable the Claude Code hook for a session:

```bash
MDPREVIEW_DISABLE=1 claude
```

Try the examples:

```bash
mdpreview examples/sample.md
mdpreview examples/broken-mermaid.md
```

## How it works

| Piece | Role |
|-------|------|
| `bin/mdpreview` | Writes the requested file path into a per-session state dir and, if no watcher is alive for that session, splits the owning iTerm2 session via AppleScript and runs `mdpreview --watch <session-id>` there. The watcher polls the file every second, pre-renders Mermaid blocks, then clears and redraws with `mdcat`. |
| `hooks/md-preview.sh` | Claude Code `PostToolUse` hook for `Write\|Edit\|MultiEdit`; launches `mdpreview` detached for `.md` files. |
| `app/` | AppleScript droplet registered as the default `.md` handler so Finder and OSC 8 links route to `mdpreview`. |
| `extras/iterm-light-palette` | Optional: applies a GitHub Light ANSI palette and Minimum Contrast to iTerm2's light-mode colors. Quit iTerm2 and run it from Terminal.app; it backs up your prefs first. |

State lives in `~/.cache/mdpreview` (diagram cache pruned after 7 days).

## Troubleshooting

- **Pane opens in the wrong tab** — the owner is taken from `$ITERM_SESSION_ID`; if that's unset, the frontmost session is used.
- **Images blink while another pane redraws heavily** — iTerm2 Settings → General → Magic → turn off *GPU rendering*.
- **First diagram render is slow** — mermaid-cli launches headless Chrome; cached diagrams are reused afterwards.
- **Cmd+click opens another app** — Semantic History isn't set, or the link is OSC 8 (install `MD Preview.app`).

## Uninstall

```bash
./uninstall.sh
```

## License

[MIT](LICENSE)
