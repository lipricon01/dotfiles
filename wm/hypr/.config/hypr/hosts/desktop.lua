-- Host-specific Hyprland configuration for: desktop
-- Loaded automatically by ~/.config/hypr/hyprland.lua when hostname == "desktop"
-- Tip: Run `hyprctl monitors` on your desktop to inspect output names (e.g. DP-1, HDMI-A-1).

------------------
---- MONITORS ----
------------------
-- Primary desktop monitor example (uncomment & adjust to match `hyprctl monitors`):
-- hl.monitor({
--     output   = "DP-1",
--     mode     = "2560x1440@144",
--     position = "0x0",
--     scale    = "1.0",
-- })

-- Secondary desktop monitor example:
-- hl.monitor({
--     output   = "HDMI-A-1",
--     mode     = "1920x1080@60",
--     position = "2560x0",
--     scale    = "1.0",
-- })

-- Default auto-configuration for any connected desktop monitor
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1.0",
})

-------------------------------
---- DESKTOP INPUT & GPU   ----
-------------------------------
-- Uncomment for raw mouse input on desktop gaming mice:
-- hl.config({
--     input = {
--         accel_profile = "flat",
--         force_no_accel = false,
--         sensitivity = 0.0,
--     },
-- })

-- Uncomment if using an NVIDIA desktop GPU:
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
