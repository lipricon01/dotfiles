-- Host-specific Hyprland configuration for: cons (Laptop)
-- Loaded automatically by ~/.config/hypr/hyprland.lua when hostname == "cons"

------------------
---- MONITORS ----
------------------
hl.monitor({
    output   = "eDP-1",
    mode     = "2880x1620@120",
    position = "0x0",
    scale    = "1.25",
})

-- Fallback for external monitors plugged into the laptop
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

----------------------------------
---- LAPTOP INPUT & TOUCHPAD  ----
----------------------------------
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- Per-device touchpad sensitivity override
hl.device({
    name          = "asup1a04:00-093a:300b-touchpad",
    sensitivity   = 0.3,
    scroll_factor = 0.25,
})
