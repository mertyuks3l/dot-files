-- The programs run at startup

hl.on("hyprland.start", function()
    -- Desktop shell (bar, panels, notifications, lock screen, wallpaper)
    -- Random startup wallpaper is triggered by [hooks].started in noctalia/config.toml
    hl.exec_cmd("noctalia")

    -- --- KDE integration (things Plasma normally starts for you) ---
    -- Authentication agent (password prompts, Dolphin "Open as admin", etc.)
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    -- Unlock KWallet with the login password (kwallet-pam)
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    -- Rebuild the KDE service cache so Dolphin's "Open With" menu is populated outside Plasma
    hl.exec_cmd("kbuildsycoca6 --noincremental")
end)
