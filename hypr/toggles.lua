-- Runtime toggles (power save, focus mode, touchpad)
--
-- Hyprland re-runs the whole config on every reload, and Noctalia triggers a reload
-- each time it rewrites noctalia.lua (e.g. on wallpaper change). The state is therefore
-- kept as marker files in this Hyprland instance's runtime dir: it survives reloads
-- and resets to the defaults at the next login.

local T = {}

local stateDir = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/hypr/" .. (os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "none")

local function path(name)
    return stateDir .. "/toggle-" .. name
end

function T.is_on(name)
    local f = io.open(path(name), "r")
    if f then f:close() end
    return f ~= nil
end

-- Apply the saved state. Called at the end of hyprland.lua and after every toggle.
function T.apply()
    local powersave = T.is_on("powersave")
    local focus     = T.is_on("focus")
    local touchpad  = T.is_on("touchpad")

    hl.config({
        animations = { enabled = not (powersave or focus) },
        decoration = {
            rounding = powersave and 0 or 20,
            blur     = { enabled = not powersave },
            shadow   = { enabled = not powersave },
        },
    })

    -- The touchpad also exposes a phantom mouse device. Both are off by default.
    hl.device({ name = "elan0718:00-04f3:30fd-touchpad", enabled = touchpad })
    hl.device({ name = "elan0718:00-04f3:30fd-mouse",    enabled = touchpad })
end

-- Flip a toggle, apply it, and return the new state
function T.flip(name)
    if T.is_on(name) then
        os.remove(path(name))
    else
        local f = io.open(path(name), "w")
        if f then f:close() end
    end
    T.apply()
    return T.is_on(name)
end

return T
