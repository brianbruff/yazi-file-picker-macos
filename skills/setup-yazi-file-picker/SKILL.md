---
name: setup-yazi-file-picker
description: Set up the Yazi file picker for macOS file dialogs (Hammerspoon + iTerm2) from scratch. Use when the user wants Cmd+Alt+Y to pick files with Yazi in Open/Save dialogs, or asks to install or fix yazi-file-picker-macos.
---

# Set up the Yazi file picker on macOS

End state: pressing Cmd+Alt+Y in any app's file dialog opens Yazi in an iTerm2 window; choosing a file with Enter closes the window and opens that file in the dialog.

The script is `yazi-picker.lua` in the root of the repo https://github.com/brianbruff/yazi-file-picker-macos. Work through the steps in order and check each one before moving on.

## 1. Check prerequisites

```bash
which brew
ls -d /Applications/iTerm.app /Applications/Hammerspoon.app
whence -p yazi    # zsh; in bash use: type -P yazi
ls ~/.hammerspoon/init.lua
```

- No Homebrew: stop and tell the user to install it from https://brew.sh. Its installer asks for their password.
- Use `whence -p` (or `type -P`), not `which`: many people wrap `yazi` in a shell function, and `which` prints the function instead of the binary path.
- If any of these are missing, install them:
  ```bash
  brew install yazi
  brew install --cask iterm2
  brew install --cask hammerspoon
  ```

## 2. Install the script

1. Copy `yazi-picker.lua` to `~/.hammerspoon/yazi-picker.lua`. Get it from a local clone of the repo, or from https://raw.githubusercontent.com/brianbruff/yazi-file-picker-macos/main/yazi-picker.lua
2. If the yazi path from step 1 is not `/opt/homebrew/bin/yazi`, change the `YAZI` line in the copy.
3. Load the script from `~/.hammerspoon/init.lua`. Create the file if it doesn't exist. If it already exists, add one line and leave the rest of the user's config alone:
   ```lua
   require("yazi-picker")
   ```
   Skip this if the line is already there.

## 3. Accessibility permission (only the user can do this)

Hammerspoon needs Accessibility permission to send keystrokes. You cannot grant it yourself, and you must not click Allow for the user.

```bash
open -a Hammerspoon
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

Ask the user to switch **Hammerspoon** on in that list. If it isn't listed, they click **+** and choose `/Applications/Hammerspoon.app`. Then restart Hammerspoon and check:

```bash
osascript -e 'quit app "Hammerspoon"'; sleep 2; open -a Hammerspoon; sleep 3
hs -c 'print(hs.accessibilityState(), #hs.hotkey.getHotkeys())'
```

You want `true` followed by a number of at least 1.

- `false` right after the user turned it on is common: Hammerspoon often only picks up the permission after a restart. If it is still `false` after a restart, the switch went to a stale entry. Ask the user to switch Hammerspoon off and on again (or remove it and add it again), then restart and check once more.
- If `hs` fails with "message port" errors right after a reload, that is normal. Run the check again.
- `hs` only works when Hammerspoon has loaded `require("hs.ipc")`, which `yazi-picker.lua` does.

## 4. Test

`osascript` usually cannot send keystrokes, but Hammerspoon can, so open a test dialog through it:

```bash
hs -c 'hs.application.launchOrFocus("TextEdit"); hs.timer.doAfter(1, function() hs.eventtap.keyStroke({"cmd"}, "o") end)'
```

You cannot press the hotkey or use Yazi for the user. Ask them to press Cmd+Alt+Y, pick a file and press Enter, and tell you which step failed if it doesn't work:

| What happens | Likely cause and fix |
|---|---|
| No iTerm2 window | Hotkey not loaded: check `#hs.hotkey.getHotkeys()`, check `require("yazi-picker")` is in init.lua, then reload with `hs -c 'hs.reload()'` |
| iTerm2 window stays open after the pick | iTerm2 → Settings → Profiles → Session: set it to close the session when it ends |
| Dialog doesn't fill in, or the typing is garbled | Delays too short for that app: increase the `hs.timer.doAfter` values (0.3 / 0.4 / 0.5 / 0.5) |
| Yazi shows "command not found" | Wrong `YAZI` path: see step 1 |

Reload after every edit: `hs -c 'hs.reload()'`.

## Limits

- Needs file dialogs that support "Go to folder" with Cmd+Shift+G, as the standard macOS panels do. Apps with their own custom pickers may not.
- iTerm2 only. Other terminals need a different launch command.
