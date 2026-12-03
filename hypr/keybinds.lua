-- Keybinds for my setup

local P = require("programs")
local exec = hl.dsp.exec_cmd
local ipc = P.ipc

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

local function bind(keys, dispatcher, opts)
    return hl.bind(keys, dispatcher, opts)
end

local function notify(title, body)
    hl.exec_cmd(string.format("notify-send -u low -t 2000 %q %q", title, body))
end

-- hl.get_config may return a boolean or 0/1 depending on the option
local function is_on(key)
    local v = hl.get_config(key)
    return v == true or v == 1
end


-------------------
---- BASICS ----
-------------------

bind(mainMod .. " + Q",      hl.dsp.window.close())
bind(mainMod .. " + Return", exec(P.terminal))
bind(mainMod .. " + E",      exec(P.fileManager))
bind(mainMod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
bind(mainMod .. " + Space",  exec(P.menu))
bind(mainMod .. " + X",      hl.dsp.layout("togglesplit")) -- dwindle
bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
bind("CTRL + ALT + Delete",  exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Move focus with mainMod + arrow keys
bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Move windows with mainMod + SHIFT + arrow keys
bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Resize windows with mainMod + CTRL + arrow keys (repeat while held)
bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + left",  hl.dsp.window.resize({ x = -30, y = 0,   relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -30, relative = true }), { repeating = true })
bind(mainMod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }), { repeating = true })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Cycle through existing workspaces with mainMod + Tab
bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })


-------------------------------
---- MEDIA / HARDWARE KEYS ----
-------------------------------
-- Noctalia shows its own OSD for these

bind("XF86AudioRaiseVolume",  exec(ipc .. "volume-up"),       { locked = true, repeating = true })
bind("XF86AudioLowerVolume",  exec(ipc .. "volume-down"),     { locked = true, repeating = true })
bind("XF86AudioMute",         exec(ipc .. "volume-mute"),     { locked = true })
bind("XF86AudioMicMute",      exec(ipc .. "mic-mute"),        { locked = true })
bind("XF86MonBrightnessUp",   exec(ipc .. "brightness-up"),   { locked = true, repeating = true })
bind("XF86MonBrightnessDown", exec(ipc .. "brightness-down"), { locked = true, repeating = true })

bind("XF86AudioNext",  exec(ipc .. "media next"),     { locked = true })
bind("XF86AudioPause", exec(ipc .. "media toggle"),   { locked = true })
bind("XF86AudioPlay",  exec(ipc .. "media toggle"),   { locked = true })
bind("XF86AudioPrev",  exec(ipc .. "media previous"), { locked = true })


---------------------------
---- TOGGLES (were scripts) ----
---------------------------

-- Power save: animations, rounded corners, blur, shadows + power profile
bind(mainMod .. " + SHIFT + B", function()
    if is_on("decoration.blur.enabled") then
        hl.config({
            animations = { enabled = false },
            decoration = { rounding = 0, blur = { enabled = false }, shadow = { enabled = false } },
        })
        hl.exec_cmd(ipc .. "power-set power-saver")
        notify("Hyprland", "Power Saving: ON")
    else
        hl.config({
            animations = { enabled = true },
            decoration = { rounding = 20, blur = { enabled = true }, shadow = { enabled = true } },
        })
        hl.exec_cmd(ipc .. "power-set balanced")
        notify("Hyprland", "Power Saving: OFF (Eye Candy Mode)")
    end
end)

-- Focus mode: enable/disable animations
bind(mainMod .. " + SHIFT + F", function()
    if is_on("animations.enabled") then
        hl.config({ animations = { enabled = false } })
        notify("Hyprland", "Focus mode: ON")
    else
        hl.config({ animations = { enabled = true } })
        notify("Hyprland", "Focus mode: OFF")
    end
end)

-- Touchpad (disabled at startup in hyprland.lua)
local touchpadEnabled = false
bind(mainMod .. " + SHIFT + T", function()
    touchpadEnabled = not touchpadEnabled
    hl.device({ name = "elan0718:00-04f3:30fd-touchpad", enabled = touchpadEnabled })
    hl.device({ name = "elan0718:00-04f3:30fd-mouse",    enabled = touchpadEnabled })
    notify("Touchpad", touchpadEnabled and "Enabled" or "Disabled")
end)


---------------------
---- SCREENSHOTS ----
---------------------
-- Noctalia built-in screenshot tool (respects [shell.screenshot] settings)

bind("Print",                  exec(ipc .. "screenshot-region"))      -- select a region
bind("SHIFT + Print",          exec(ipc .. "screenshot-fullscreen"))  -- focused monitor
bind(mainMod .. " + Print",    exec(ipc .. "screenshot-window"))      -- active window
bind("CTRL + Print",           exec(ipc .. "screenshot-annotate"))    -- freeze screen & annotate


------------------
---- NOCTALIA ----
------------------

bind(mainMod .. " + Escape",    exec(ipc .. "panel-toggle control-center"))
bind(mainMod .. " + L",         exec(ipc .. "session lock"))
bind(mainMod .. " + SHIFT + L", exec(ipc .. "panel-toggle session"))
bind(mainMod .. " + W",         exec(ipc .. "panel-toggle wallpaper"))
bind(mainMod .. " + SHIFT + W", exec(ipc .. "wallpaper-random"))
bind(mainMod .. " + comma",     exec(ipc .. "settings-toggle"))
bind("ALT + Tab",               exec(ipc .. "window-switcher hold"))
bind("ALT + SHIFT + Tab",       exec(ipc .. "window-switcher hold reverse"))


------------------
---- KDE APPS ----
------------------

bind(mainMod .. " + I",          exec(P.settings))      -- System Settings
bind(mainMod .. " + K",          exec(P.editor))        -- Kate
bind(mainMod .. " + equal",      exec(P.calculator))    -- KCalc
bind("CTRL + SHIFT + Escape",    exec(P.systemMonitor)) -- System Monitor


------------------------
---- WEB APPS ETC. ----
------------------------

bind(mainMod .. " + B",         exec(P.browser))
bind(mainMod .. " + C",         exec(P.browser .. " --app=https://claude.ai"))
bind(mainMod .. " + G",         exec(P.browser .. " --app=https://gemini.google.com"))
bind(mainMod .. " + P",         exec("spotify"))
bind(mainMod .. " + Y",         exec(P.browser .. " --new-window https://youtube.com"))
bind(mainMod .. " + SHIFT + Y", exec(P.browser .. " --app=https://music.youtube.com"))
bind(mainMod .. " + D",         exec(P.browser .. " https://drive.google.com/drive/my-drive"))
bind(mainMod .. " + M",         exec(P.browser .. " --app='https://mail.google.com/mail/u/0/#inbox'"))
bind(mainMod .. " + SHIFT + M", exec(P.browser .. " --app='https://mail.google.com/mail/u/1/#inbox'"))
