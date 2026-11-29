-- Yazi file picker for macOS file dialogs (Hammerspoon + iTerm2)
-- Cmd+Alt+Y while a file dialog is open: pick a file in Yazi, it gets opened in the dialog.

require("hs.ipc") -- lets the `hs` command-line tool talk to Hammerspoon (e.g. `hs -c "hs.reload()"`)

-- Real binary path, not a shell function: check with `whence -p yazi` (zsh) or `type -P yazi` (bash)
local YAZI = "/opt/homebrew/bin/yazi"

hs.hotkey.bind({"cmd", "alt"}, "Y", function()
  local app  = hs.application.frontmostApplication()
  local tmp  = os.tmpname()
  local done = tmp .. ".done"

  -- iTerm2 runs `command` without a shell, so wrap it in sh for the `;` chaining
  local cmd = "/bin/sh -c '" .. YAZI .. " --chooser-file=" .. tmp ..
              "; touch " .. done .. "'"

  hs.osascript.applescript(string.format([[
    tell application "iTerm2"
      create window with default profile command "%s"
      activate
    end tell
  ]], cmd))

  local started = os.time()
  local poll
  poll = hs.timer.doEvery(0.25, function()
    if not hs.fs.attributes(done) then
      -- give up if the iTerm window was closed by hand and Yazi never finished
      if os.time() - started > 600 then poll:stop(); os.remove(tmp) end
      return
    end
    poll:stop()
    os.remove(done)

    local f = io.open(tmp)
    local path = f and f:read("*l")
    if f then f:close() end
    os.remove(tmp)
    if not path or path == "" then return end

    app:activate()
    hs.timer.doAfter(0.3, function()
      hs.eventtap.keyStroke({"cmd", "shift"}, "g")
      hs.timer.doAfter(0.4, function()
        hs.eventtap.keyStroke({"cmd"}, "a") -- replace whatever the field remembers
        hs.eventtap.keyStrokes(path)
        -- Return too soon after typing hits the sheet before it has read the path, leaving it stuck open
        hs.timer.doAfter(0.5, function()
          hs.eventtap.keyStroke({}, "return")
          hs.timer.doAfter(0.5, function()
            hs.eventtap.keyStroke({}, "return")
          end)
        end)
      end)
    end)
  end)
end)
