# yazi-file-picker-macos

Use [Yazi](https://github.com/sxyazi/yazi) to pick files in any macOS Open/Save dialog.

Press **Cmd+Alt+Y** while a file dialog is open. Yazi opens in an iTerm2 window; pick a file with **Enter**, the window closes, and the file opens in the dialog. Finder's browsing is skipped completely.

## How it works

A [Hammerspoon](https://www.hammerspoon.org) hotkey opens an iTerm2 window running `yazi --chooser-file=<tmp>`. When Yazi exits, a marker file appears. Hammerspoon then reads the chosen path, switches back to the original app, opens "Go to folder" with Cmd+Shift+G, types the path and presses Return twice to select and open the file.

## Requirements

- macOS with [Homebrew](https://brew.sh)
- [iTerm2](https://iterm2.com), [Yazi](https://github.com/sxyazi/yazi), [Hammerspoon](https://www.hammerspoon.org)

## Install

1. Install the tools you don't have yet:

   ```bash
   brew install yazi
   ```

   ```bash
   brew install --cask iterm2 hammerspoon
   ```

2. Copy the script into Hammerspoon's config folder:

   ```bash
   mkdir -p ~/.hammerspoon && curl -fsSL https://raw.githubusercontent.com/brianbruff/yazi-file-picker-macos/main/yazi-picker.lua -o ~/.hammerspoon/yazi-picker.lua
   ```

3. Load it from your Hammerspoon config. This adds one line and keeps anything else already in the file:

   ```bash
   grep -qx 'require("yazi-picker")' ~/.hammerspoon/init.lua 2>/dev/null || echo 'require("yazi-picker")' >> ~/.hammerspoon/init.lua
   ```

4. Check where Yazi is installed:

   ```bash
   whence -p yazi
   ```

   If it doesn't print `/opt/homebrew/bin/yazi`, change the `YAZI` line at the top of `~/.hammerspoon/yazi-picker.lua`. Use `whence -p` rather than `which`, because `which` shows a shell function if you've wrapped `yazi` in one.

5. Start Hammerspoon and give it Accessibility permission:

   ```bash
   open -a Hammerspoon
   ```

   Turn on **Hammerspoon** in System Settings → Privacy & Security → Accessibility. If it isn't listed, click **+** and add `/Applications/Hammerspoon.app`.

6. **Quit and reopen Hammerspoon.** It often only picks up the new permission after a restart.

## Use

1. In any app, open a file dialog (e.g. Cmd+O in TextEdit).
2. Press **Cmd+Alt+Y**.
3. Pick a file in Yazi and press **Enter**.

## Set it up with an agent

[`skills/setup-yazi-file-picker/SKILL.md`](skills/setup-yazi-file-picker/SKILL.md) is a skill that lets a coding agent such as Claude Code do the whole setup from scratch: check prerequisites, install, guide you through the permission, verify and test. To make it available in every Claude Code session, run this from a clone of the repo:

```bash
mkdir -p ~/.claude/skills && cp -r skills/setup-yazi-file-picker ~/.claude/skills/
```

Then ask the agent to "set up the yazi file picker".

## Troubleshooting

| What happens | Fix |
|---|---|
| Nothing happens on Cmd+Alt+Y | Hammerspoon menu bar icon → Reload Config. Check `~/.hammerspoon/init.lua` contains `require("yazi-picker")` |
| Yazi opens but the dialog doesn't fill in | Accessibility permission isn't active: switch it off and on for Hammerspoon, then restart Hammerspoon |
| iTerm2 window stays open after picking | iTerm2 → Settings → Profiles → Session: close the session when it ends |
| Typing into the dialog is garbled or too early | Increase the `hs.timer.doAfter` delays in `yazi-picker.lua` |
| "command not found" in the iTerm2 window | Fix the `YAZI` path (step 4) |

Check the permission from a terminal with `hs -c 'print(hs.accessibilityState())'`, which should print `true`.

## Limits

- Works with dialogs that support "Go to folder" (Cmd+Shift+G), as the standard macOS panels do. Apps with their own custom pickers may not.
- iTerm2 only.
- If you close the iTerm2 window without picking, Hammerspoon stops waiting after 10 minutes.
