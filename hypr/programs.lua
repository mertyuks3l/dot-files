-- The programs I use (KDE apps from the CachyOS KDE Plasma install)
-- Use from other modules with: local P = require("programs")

local P = {}

P.ipc           = "noctalia msg "          -- Noctalia v5 IPC, e.g. P.ipc .. "panel-toggle launcher"
P.terminal      = "alacritty"
P.fileManager   = "dolphin"
P.editor        = "kate"
P.browser       = "google-chrome-stable"
P.systemMonitor = "plasma-systemmonitor"
P.settings      = "systemsettings"
P.calculator    = "kcalc"
P.menu          = P.ipc .. "panel-toggle launcher"

return P
