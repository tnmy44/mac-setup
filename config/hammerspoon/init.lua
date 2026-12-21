-- Hammerspoon init file

function bindApp(key, appName)
    hs.hotkey.bind({"alt"}, key, function()
        hs.application.launchOrFocus(appName)
    end)
end

function bindAlert(key, alertMsg)
    hs.hotkey.bind({"alt"}, key, function()
        hs.alert.show(alertMsg)
    end)
end

-- Function to read file content
function readFile(path)
    pattern = "^bind"
    local file = io.open(path, "r")
    if not file then return nil end

    local matchedLines = {}
    for line in file:lines() do
        if string.match(line, pattern) then
            table.insert(matchedLines, line)
        end
    end
    file:close()

    return table.concat(matchedLines, "\n")
end

function bindHelp(key)
    hs.hotkey.bind({"alt"}, key, function()
        local path = hs.configdir .. "/init.lua"
        local content = readFile(path)
        if content then
            -- Alerts truncate long text; for large files use hs.dialog or hs.notify
            hs.alert.show(content, 5) -- 5 second duration
        else
            hs.alert.show("File not found: " .. path)
        end
    end)
end

bindApp              ("1", "Google Chrome")
bindAlert            ("2", "Press Option + ? to show help") -- free slot
bindApp              ("3", "iTerm")
bindAlert            ("4", "Press Option + ? to show help") -- free slot
bindApp              ("5", "Claude")
bindAlert            ("6", "Press Option + ? to show help") -- free slot
bindAlert            ("7", "Press Option + ? to show help") -- free slot
bindAlert            ("8", "Press Option + ? to show help") -- free slot
bindAlert            ("9", "Press Option + ? to show help") -- free slot
bindApp              ("0", "WhatsApp")
bindHelp             ("/") -- ?

-- Secure Keyboard Entry: while an app holds it, macOS blocks Option-only hotkeys.
-- Chrome sometimes keeps holding it after you leave a password field.
local function secureInputHolder()
    local out = hs.execute("ioreg -l -w 0 | grep -o '\"kCGSSessionSecureInputPID\"=[0-9]*' | head -1")
    local pid = tonumber(out and out:match("=(%d+)"))
    return pid and hs.application.applicationForPID(pid), pid
end

-- Warn once, and only when the lock looks stuck: held by an app that is not in front
-- (so typing a password in the front app stays silent).
local secureInputWarned = false
secureInputTimer = hs.timer.doEvery(5, function()
    if not hs.eventtap.isSecureInputEnabled() then secureInputWarned = false; return end
    if secureInputWarned then return end
    local app, pid = secureInputHolder()
    local front = hs.application.frontmostApplication()
    if app and front and app:pid() == front:pid() then return end
    secureInputWarned = true
    hs.alert.show("Secure Input stuck (" .. (app and app:name() or ("PID " .. tostring(pid))) ..
        ") - press Ctrl+Option+S to release", 4)
end)

-- Ctrl+Option+S: release a stuck lock. Ctrl keeps this hotkey working while the lock is on.
-- Only the holding app can drop the lock, so for Chrome this restarts it via
-- chrome://restart, which reopens all windows and tabs (not incognito ones).
hs.hotkey.bind({"ctrl", "alt"}, "s", function()
    if not hs.eventtap.isSecureInputEnabled() then
        hs.alert.show("Secure Input is off - hotkeys should work")
        return
    end
    local app, pid = secureInputHolder()
    if app and app:bundleID() == "com.google.Chrome" then
        hs.alert.show("Restarting Chrome to release Secure Input")
        hs.osascript.applescript('tell application "Google Chrome" to set URL of active tab of front window to "chrome://restart"')
    else
        hs.alert.show("Secure Input held by " .. (app and app:name() or ("PID " .. tostring(pid))) ..
            " - quit that app to release it", 4)
    end
end)
