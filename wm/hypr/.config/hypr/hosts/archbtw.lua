-- Host-specific Hyprland configuration for: archbtw (Desktop)
-- Loaded automatically by ~/.config/hypr/hyprland.lua when hostname == "archbtw"

------------------
---- MONITORS ----
------------------
hl.monitor({
    output   = "DP-1",
    mode     = "3440x1440@165",
    position = "0x0",
    scale    = "1",
})

-- Fallback for any other connected monitor
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})
