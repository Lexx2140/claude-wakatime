# claude-wakatime

A [Claude Code](https://claude.com/claude-code) plugin that counts the time you spend working with Claude in [WakaTime](https://wakatime.com), under the project you're working on.

Editor plugins only see time spent in the editor. A long session with Claude (talking it through, reviewing, letting it run tools) mostly happens outside the editor, so that time goes missing. This plugin sends WakaTime a heartbeat from inside Claude Code itself.

Works wherever Claude Code runs: the CLI, the Code tab of the Claude desktop app, the VS Code extension, and Claude Code inside WSL or on Linux/macOS.

## How it works

The plugin adds three [hooks](https://docs.claude.com/en/docs/claude-code/hooks). Each one runs `wakatime-cli` in the background:

| Hook | When it fires |
|---|---|
| `UserPromptSubmit` | you send a message |
| `PostToolUse` | Claude finishes a tool call (edit, read, shell…) |
| `Stop` | Claude finishes its reply |

Each heartbeat carries:

- **Project:** the name of the git repo's root folder. If the working folder isn't in a repo, its own name. Sessions with no project folder (the desktop app's temporary folders) go under `Claude (no folder)`.
- **Entity:** the file, sent as a write, when the tool call edited a file. Otherwise the app `Claude Code`.
- **Category:** `ai coding`.

WakaTime joins heartbeats that are less than 15 minutes apart, so a whole conversation counts, including the time you spend reading Claude's replies and typing the next message.

The hook never slows down or interrupts Claude. `wakatime-cli` runs detached, and any error is ignored.

## Requirements

- **PowerShell 7** (`pwsh`) on the `PATH`, in every environment where Claude Code runs (also inside WSL).
  - Windows: `winget install Microsoft.PowerShell`
  - Linux/WSL: [install guide](https://learn.microsoft.com/powershell/scripting/install/installing-powershell-on-linux)
  - macOS: `brew install powershell`
- **wakatime-cli**, set up with your API key in `~/.wakatime.cfg`. Any WakaTime editor plugin installs and sets it up. The plugin looks for:
  - Windows: `~/.wakatime/wakatime-cli-windows-*.exe`
  - Linux/WSL/macOS: `~/.wakatime/wakatime-cli`

## Install

In a terminal:

```sh
claude plugin marketplace add Lexx2140/claude-wakatime
claude plugin install claude-wakatime@claude-wakatime
```

Or inside Claude Code: `/plugin marketplace add Lexx2140/claude-wakatime`, then `/plugin install claude-wakatime@claude-wakatime`.

Start a new session afterwards; hooks load at session start.

**WSL:** if you also run Claude Code inside WSL, run the same two commands there. WSL keeps its own plugins folder.

## Update / remove

```sh
claude plugin marketplace update claude-wakatime
claude plugin update claude-wakatime@claude-wakatime
claude plugin uninstall claude-wakatime@claude-wakatime
```

## Check that it works

Send one message in a new Claude Code session, then:

```sh
~/.wakatime/wakatime-cli --today        # Windows: ~/.wakatime/wakatime-cli-windows-amd64.exe --today
```

The [WakaTime dashboard](https://wakatime.com/dashboard) shows the time under your project, with the editor `Claude Code` and the category *AI Coding*.

### Debug

Two environment variables, read by the hook script:

| Variable | Effect |
|---|---|
| `WAKA_HOOK_DRYRUN=1` | print the `wakatime-cli` arguments instead of sending |
| `WAKA_HOOK_LOG=<file>` | append one line per heartbeat to `<file>` |

Try the script by hand with a sample hook payload:

```powershell
$env:WAKA_HOOK_DRYRUN = 1
'{"hook_event_name":"Stop","cwd":"C:\\code\\myrepo"}' | pwsh -NoProfile -File hooks/wakatime-heartbeat.ps1
```

## Privacy

Only what any WakaTime editor plugin sends: the project name, the path of a file Claude edited, timestamps and the category. It goes through your own `wakatime-cli` to your own WakaTime account (or whatever `api_url` your `~/.wakatime.cfg` points to). Your prompts, Claude's replies and file contents are never sent.

## Notes

- Some WakaTime editor extensions (for example recent VS Code ones) also track AI activity. Your total isn't counted twice, because WakaTime builds one timeline. But time can be split between two project names if the two tools name the project differently.
- The plain chat in the Claude desktop or web app (not Claude Code) has no hooks, so this plugin can't track it.

## License

[MIT](LICENSE)
