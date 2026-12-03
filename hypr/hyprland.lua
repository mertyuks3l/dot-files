-- My Hyprland (Lua config) + Noctalia v5 + KDE apps setup
-- Docs: https://wiki.hypr.land/configuring/
-- API stubs (for editor autocompletion): /usr/share/hypr/stubs/hl.meta.lua

-- Modules live next to this file in ~/.config/hypr/
require("programs")
require("keybinds")
require("rules")
require("autostart")

-- Noctalia color template writes ~/.config/hypr/noctalia.lua.
-- It is guarded so the config still loads before Noctalia has generated it.
-- (Noctalia looks for this exact text so it doesn't append it again:)
-- require("noctalia").apply_theme()
local ok, noctalia = pcall(require, "noctalia")
if ok and type(noctalia) == "table" and noctalia.apply_theme then
    noctalia.apply_theme()
end


------------------
---- MONITORS ----
------------------
-- For display names use: hyprctl monitors

hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@144",
    position = "0x0",
    scale    = 1.20,
})

hl.monitor({
    output    = "HDMI-A-1",
    mode      = "1920x1080@60",
    position  = "auto-center-left",
    scale     = 1.20,
    transform = 3,
})

-- Fallback for any other monitor / projector plugged in
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "16")
hl.env("HYPRCURSOR_SIZE", "16")
hl.env("XCURSOR_THEME", "breeze_cursors")

-- KDE / Qt integration
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "kde")            -- KDE apps use the same theme/colors/icons as Plasma (plasma-integration)
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XDG_MENU_PREFIX", "plasma-")             -- Fixes empty "Open With" menu in Dolphin outside Plasma
hl.env("TERMINAL", "alacritty")                  -- Noctalia launcher uses this for Terminal=true apps


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,
        layout   = "dwindle",
    },

    decoration = {
        rounding       = 20,
        rounding_power = 2,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = true,
            xray     = true,
            size     = 3,
            passes   = 2,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    misc = {
        force_default_wallpaper = 0,    -- Disable the anime mascot wallpapers
        disable_hyprland_logo   = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    cursor = {
        no_hardware_cursors = 2,        -- auto (only use software cursor when required by GPU)
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    scrolling = {
        focus_fit_method = 1,
    },
})

-- Curves
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

-- Animations (same values as my old hyprland.conf)
hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "tr",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse  = 1,
        sensitivity   = -0.35, -- -1.0 - 1.0, 0 means no modification.
        accel_profile = "flat", -- disable mouse acceleration (comment out for default adaptive)

        touchpad = {
            natural_scroll = true,
            scroll_factor  = 0.5,
        },
    },
})

-- 3 finger horizontal swipe switches workspaces
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Touchpad (and its phantom mouse device) are disabled by default.
-- Toggle with SUPER + SHIFT + T (see keybinds.lua).
hl.device({ name = "elan0718:00-04f3:30fd-touchpad", enabled = false })
hl.device({ name = "elan0718:00-04f3:30fd-mouse",    enabled = false })
