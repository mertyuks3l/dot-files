-- Window, workspace and layer rules

-----------------------------------------------
---- "Smart gaps" / "No gaps when only" ----
-----------------------------------------------
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })

hl.window_rule({
    name  = "no-gaps-wtv1",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})

hl.window_rule({
    name  = "no-gaps-f1",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding    = 0,
})


--------------------
---- WORKSPACES ----
--------------------

-- Workspaces 1-8 on the laptop screen
for i = 1, 8 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1" })
end

-- Workspaces 9 and 10 on the (vertical) external monitor, scrolling layout
hl.workspace_rule({
    workspace   = "9",
    monitor     = "HDMI-A-1",
    layout      = "scrolling",
    layout_opts = { direction = "up" },
})

hl.workspace_rule({
    workspace   = "10",
    monitor     = "HDMI-A-1",
    default     = true,
    layout      = "scrolling",
    layout_opts = { direction = "up" },
})


----------------------
---- WINDOW RULES ----
----------------------

hl.window_rule({
    -- Ignore maximize requests from all apps
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- VLC: no rounded corners
hl.window_rule({
    name  = "vlc-no-rounding",
    match = { class = "^vlc$" },
    rounding = 0,
})

-- Noctalia settings window
hl.window_rule({
    name  = "noctalia-settings",
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size  = "monitor_w*0.5625 monitor_h*0.85",
})

-- KDE file picker (xdg-desktop-portal-kde)
hl.window_rule({
    name  = "float-kde-portal",
    match = { class = "^(org.freedesktop.impl.portal.desktop.kde|xdg-desktop-portal-kde)$" },
    float  = true,
    size   = "900 600",
    center = true,
})

-- KDE polkit password prompt
hl.window_rule({
    name  = "float-kde-polkit",
    match = { class = "^(org.kde.polkit-kde-authentication-agent-1)$" },
    float  = true,
    center = true,
})

-- Small KDE utilities
hl.window_rule({
    name  = "float-kde-utils",
    match = { class = "^(org.kde.kcalc|org.kde.kwalletmanager5|org.kde.kwalletmanager|org.kde.ark|pavucontrol)$" },
    float  = true,
    center = true,
})

-- Dolphin copy/move progress dialogs
hl.window_rule({
    name  = "float-dolphin-progress",
    match = { class = "^(org.kde.dolphin)$", title = "^(Copying|Moving|Deleting|Progress Dialog).*$" },
    float = true,
})

-- Browser Picture-in-Picture video popups (Firefox: "Picture-in-Picture", Chrome: "Picture in picture")
hl.window_rule({
    name  = "picture-in-picture",
    match = { title = "^Picture[- ]in[- ][Pp]icture$" },
    float = true,
    pin   = true,
    size  = "640 360",
})


---------------------
---- LAYER RULES ----
---------------------
-- Recommended by Noctalia: it animates its own surfaces, so turn off Hyprland's
-- layer animations for them, and blur the bar/panels.

local noctaliaLayers = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$"

hl.layer_rule({
    name    = "noctalia-no-anim",
    match   = { namespace = noctaliaLayers },
    no_anim = true,
})

hl.layer_rule({
    name         = "noctalia-blur",
    match        = { namespace = noctaliaLayers },
    ignore_alpha = 0.5,
    blur         = true,
    blur_popups  = true,
})
