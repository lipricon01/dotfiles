-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- Monitor configurations are isolated per machine in ~/.config/hypr/hosts/<hostname>.lua
-- and loaded dynamically at the bottom of this file.


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "ghostty"
local fileManager = "nautilus"

local function get_hostname()
    local f = io.open("/etc/hostname", "r")
    if f then
        local host = f:read("*l")
        f:close()
        if host and host ~= "" then
            return (host:gsub("%s+", ""))
        end
    end
    local p = io.popen("uname -n")
    if p then
        local host = p:read("*l")
        p:close()
        if host and host ~= "" then
            return (host:gsub("%s+", ""))
        end
    end
    return "default"
end
local hostname = get_hostname()


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
hl.on("hyprland.start", function ()
    hl.exec_cmd("qs -c hypr-sidebar")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh --restore")
    hl.exec_cmd("vicinae server")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    -- hl.exec_cmd("imwheel --kill --buttons \"4 5\"")
    -- hl.exec_cmd("hyprlock")
    hl.exec_cmd("sh -c 'cfg=\"$HOME/.config/hypr/hypridle-$(cat /etc/hostname 2>/dev/null).conf\"; [ -f \"$cfg\" ] && exec hypridle -c \"$cfg\" || exec hypridle'")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

local homeDir = os.getenv("HOME") or "/home/con"
local function readBarState(key, default)
    local statePath = (os.getenv("XDG_STATE_HOME") or (homeDir .. "/.local/state")) .. "/hypr-sidebar/bars.json"
    local f = io.open(statePath, "r")
    if not f then return default end
    local txt = f:read("*a") or ""
    f:close()
    local strVal = txt:match('"' .. key .. '"%s*:%s*"([^"]+)"')
    if strVal ~= nil then return strVal end
    local rawVal = txt:match('"' .. key .. '"%s*:%s*(%a+)')
    if rawVal == "true" then return true end
    if rawVal == "false" then return false end
    return default
end
local activeLayout = readBarState("layout", "dwindle") == "scrolling" and "scrolling" or "dwindle"
local dotnetRoot = homeDir .. "/.local/share/dotnetup/dotnet"
local dotnetBin = io.open(dotnetRoot .. "/dotnet", "r")
if dotnetBin then
    dotnetBin:close()
    hl.env("DOTNET_ROOT", dotnetRoot)
    local curPath = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
    if not curPath:find(dotnetRoot, 1, true) then
        hl.env("PATH", homeDir .. "/.dotnetup:" .. dotnetRoot .. ":" .. curPath)
    end
end


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 1,

        col = {
            active_border   = { colors = {"rgba(cbb6f8ee)", "rgba(89b4faee)", "rgba(f5c2e7ee)"}, angle = 45 },
            inactive_border = "rgba(59595966)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = activeLayout,
    },

    scrolling = {
        column_width             = 0.5,
        direction                = "right",
        explicit_column_widths   = "0.333, 0.5, 0.667, 1.0",
        focus_fit_method         = 1,
        follow_focus             = true,
        fullscreen_on_one_column = false,
    },

    decoration = {
        rounding       = 5,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        dim_special      = 0.5,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled           = true,
            size              = 4,
            passes            = 2,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
            noise             = 0.015,
            contrast          = 0.95,
            brightness        = 0.90,
            vibrancy          = 0.20,
            popups            = true,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 878.5, dampening = 59.29 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split         = true, -- You probably want this
        force_split            = 2,    -- 2nd -> right, 3rd -> down, 4th -> right/smaller
        split_width_multiplier = 1.3,  -- On 3440x1440, 1720x1440 splits top/bottom instead of 2 skinny columns
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
        focus_on_activate       = true,
        close_special_on_empty  = true,
    },

    binds = {
        hide_special_on_workspace_change = true,
    },

    cursor = {
        no_warps = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },

    render = {
        direct_scanout    = 0,
        cm_auto_hdr       = 0,
        send_content_type = false,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0.3, -- -1.0 - 1.0, 0 means no modification.

        scroll_factor = 1.0,
        emulate_discrete_scroll = 2,

        touchpad = {
            natural_scroll = true,
            scroll_factor = 0.5
        },
    },
})

-- Machine-specific gestures and input devices (e.g. laptop touchpad) are loaded
-- from ~/.config/hypr/hosts/<hostname>.lua at the bottom of this file.


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Return", hl.dsp.exec_cmd(terminal .. " --class=com.ghostty.float"))
local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- closeWindowBind:set_enabled(false)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("~/.config/hypr/scripts/float-squash.sh"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("vicinae cmd launch system:browse-apps"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("vicinae cmd launch wm:switch-windows"))

-- Games/heavy apps run on the dGPU via prime-run overrides in ~/.local/share/applications/
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + T", hl.dsp.layout("togglesplit"))    -- toggle side-by-side <-> top/bottom (dwindle)
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.layout("swapsplit")) -- swap windows across the active split (left <-> right / top <-> bottom)
hl.bind(mainMod .. " + SLASH", hl.dsp.exec_cmd("qs -c hypr-sidebar ipc call settings open keybinds"))
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd("qs -c hypr-sidebar ipc call sidebar toggle"))
hl.bind(mainMod .. " + G", function()
    if hl.plugin and hl.plugin.scrolloverview and hl.plugin.scrolloverview.overview then
        hl.plugin.scrolloverview.overview("toggle all")
    end
end)
hl.bind(mainMod .. " + equal", hl.dsp.layout("colresize +conf"))
hl.bind(mainMod .. " + minus", hl.dsp.layout("colresize -conf"))

-- Lock screen & system/power menu
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("qs -c hypr-sidebar ipc call settings toggle"))

-- Browser
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("helium-browser"))

-- Screenshots (native Wayland: grim + slurp + satty)
hl.bind("Print", hl.dsp.exec_cmd('g=$(slurp); [ -n "$g" ] && grim -g "$g" - | satty --filename - --copy-command wl-copy --early-exit'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim - | satty --filename - --copy-command wl-copy --early-exit"))

-- Screen recorder (toggle: Super+Ctrl+Shift+[ silent, Super+Ctrl+Shift+] with desktop audio)
hl.bind(mainMod .. " + CTRL + SHIFT + bracketleft", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenrecord.sh"))
hl.bind(mainMod .. " + CTRL + SHIFT + bracketright", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenrecord.sh audio"))

-- Instant replay (5m buffer: Super+Ctrl+Shift+; desktop audio, Super+Ctrl+Shift+' desktop audio + mic)
hl.bind(mainMod .. " + CTRL + SHIFT + semicolon", hl.dsp.exec_cmd("~/.config/hypr/scripts/replay.sh"))
hl.bind(mainMod .. " + CTRL + SHIFT + apostrophe", hl.dsp.exec_cmd("~/.config/hypr/scripts/replay.sh mic"))

-- Clipboard manager (vicinae)
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("vicinae cmd launch clipboard:history"))
hl.bind(mainMod .. " + semicolon", hl.dsp.exec_cmd("pkill -x wl-kbptr || ~/.local/bin/wl-kbptr -o modes=floating,click -o mode_floating.source=detect || wl-kbptr -o modes=floating,click -o mode_floating.source=detect"))
hl.bind(mainMod .. " + SHIFT + semicolon", hl.dsp.exec_cmd("pkill -x wl-kbptr || ~/.local/bin/wl-kbptr || wl-kbptr"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Resize active window with mainMod + SHIFT + arrow keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -20, y = 0,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 20,  y = 0,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0,  y = 20,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0,  y = -20, relative = true }), { repeating = true })

-- Move focus with mainMod + vim keys (h/j/k/l)
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "d" }))

-- Move active window with mainMod + SHIFT + vim keys (h/j/k/l) — directional
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "d" }))

local function closeActiveSpecial()
    local sp = hl.get_active_special_workspace()
    if sp and sp.name then
        local spName = sp.name:gsub("^special:", "")
        hl.dispatch(hl.dsp.workspace.toggle_special(spName))
    end
end

-- Switch workspaces with mainMod + [0-9] (also closes any open special workspace)
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    local wsId = i
    hl.bind(mainMod .. " + " .. key, function()
        closeActiveSpecial()
        hl.dispatch(hl.dsp.focus({ workspace = wsId }))
    end)
    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({ workspace = wsId }))
        closeActiveSpecial()
    end)
end

-- Special workspaces (scratchpads: S = magic, A = extra)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + A",         hl.dsp.workspace.toggle_special("extra"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.window.move({ workspace = "special:extra" }))

-- Scroll through existing workspaces with mainMod + scroll or Tab
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + Tab",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- Cycle windows within the current workspace and bring floating windows to front
hl.bind("ALT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)
hl.bind("ALT + SHIFT + Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next("prev"))
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness (with swayosd + volume pop sound)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh vol-up"),    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh vol-down"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh vol-mute"),  { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh mic-mute"),  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh bri-up"),    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh bri-down"),  { locked = true, repeating = true })
hl.bind("Caps_Lock",            hl.dsp.exec_cmd("~/.config/hypr/scripts/osd.sh caps-lock"), { locked = true, release = true, ignore_mods = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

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

-- Layer rules for frosted glass blur on overlays
for _, ns in ipairs({ "vicinae", "hypr-keybinds", "hypr-kbd-osd" }) do
    hl.layer_rule({
        name         = "blur-" .. ns,
        match        = { namespace = "^" .. ns .. "$" },
        blur         = true,
        blur_popups  = true,
        ignore_alpha = 0.2,
    })
end

hl.window_rule({
    name        = "gsimplecal-popup",
    match       = { class = "^gsimplecal$" },
    float       = true,
    pin         = true,
    rounding    = 12,
    border_size = 0,
    move        = "(monitor_w-window_w)*0.5 48",
})

hl.window_rule({
    name     = "satty-float",
    match    = { class = "^com\\.gabm\\.satty$" },
    float    = true,
    center   = true,
    rounding = 12,
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Floating quick terminal (SUPER + SHIFT + Enter)
hl.window_rule({
    name  = "float-quick-terminal",
    match = { class = "^com\\.ghostty\\.float$" },

    float      = true,
    center     = true,
    size       = "1100 650",
    dim_around = true,
})

-- Larger centered KDE file chooser dialog (browser upload)
hl.window_rule({
    name  = "float-kde-file-portal",
    match = { class = "^(xdg-desktop-portal-kde|org\\.freedesktop\\.impl\\.portal\\.desktop\\.kde)$" },

    float  = true,
    center = true,
    size   = "46% 62%",
})

-- gsimplecal calendar popup: float at top center below Waybar clock
hl.window_rule({
    name     = "float-gsimplecal",
    match    = { class = "^gsimplecal$" },

    float    = true,
    move     = "(monitor_w-window_w)/2 36",
    pin      = true,
    rounding = 10,
})

-- Steam games: open on a new empty workspace and switch to it
hl.window_rule({
    name      = "steam-games-new-workspace",
    match     = { class = "^(steam_app_.*|gamescope|dota2|cs2|deadlock|project8)$" },

    workspace = "empty",
})

-- Minimized / scratchpad windows (special:magic & special:extra) float centered
hl.window_rule({
    name  = "float-special-magic",
    match = { workspace = "^special:(magic|extra)$" },

    float  = true,
    center = true,
    size   = "55% 82%",
})


-- Smart auto-float (desktop / archbtw only): any normal workspace with 1 window floats it centered
-- (55%x82%, or 75%x90% for Helium & Unity Editor); 2+ windows tile side-by-side.
local autoFloated = {}
local nativeFloating = {}

local function floatAndCenter(w)
    local mon = w.monitor or (w.workspace and w.workspace.monitor) or hl.get_active_monitor()
    if not mon then return end
    local scale = mon.scale or 1
    local res = (type(mon.reserved) == "table" and mon.reserved) or {}
    local rLeft   = res.left   or 0
    local rRight  = res.right  or 0
    local rTop    = res.top    or 0
    local rBottom = res.bottom or 0

    local cls = (w.class or ""):lower()
    local isBig = (cls == "helium" or cls:match("unity%-editor") ~= nil or cls == "unity")
    local ratioW = isBig and 0.75 or 0.55
    local ratioH = isBig and 0.90 or 0.82

    local monW = mon.width / scale
    local monH = mon.height / scale
    local ww = math.floor(monW * ratioW)
    local wh = math.floor(monH * ratioH)

    local availW = monW - rLeft - rRight
    local availH = monH - rTop - rBottom
    local cx = math.floor((mon.x or 0) + rLeft + (availW - ww) / 2)
    local cy = math.floor((mon.y or 0) + rTop  + (availH - wh) / 2)

    if not w.floating then
        hl.dispatch(hl.dsp.window.float({ window = w, action = "set" }))
    end
    hl.dispatch(hl.dsp.window.resize({ window = w, x = ww, y = wh, exact = true }))
    hl.dispatch(hl.dsp.window.move({ window = w, x = cx, y = cy, exact = true }))
    autoFloated[w.address] = true
end

local function isIgnoredSmartWindow(w)
    if not w or not w.class or w.class == "" then return true end
    if w.class == "com.ghostty.float" then return true end
    if w.class:lower():match("vicinae") then return true end
    if w.class:match("^steam_app_") or w.class:match("^(dota2|cs2|deadlock|project8)$") then return true end
    if nativeFloating[w.address] then return true end
    -- Ignore non-interactive popups/toasts/overlays globally (any app)
    if w.accepts_input == false then return true end
    -- Ignore untitled XWayland dropdown menus/tooltips globally (any app)
    local title = w.title or ""
    if w.xwayland and title == "" then return true end
    if w.class == "steam" and title:match("^notificationtoasts") then return true end
    return false
end

local function syncWorkspace(ws, movedWin, closingAddr)
    if not ws or ws.special then return end
    local wins = {}
    for _, o in ipairs(hl.get_workspace_windows(ws)) do
        if o.address ~= closingAddr and o.mapped and not o.hidden and not o.pinned and not isIgnoredSmartWindow(o) then
            table.insert(wins, o)
        end
    end

    if #wins == 1 then
        local only = wins[1]
        local isMoved = (movedWin ~= nil and only.address == movedWin.address)
        if (not only.fullscreen or only.fullscreen == 0) and (not only.floating or isMoved) then
            floatAndCenter(only)
        end
    elseif #wins >= 2 then
        local unfloatedOther = false
        for _, o in ipairs(wins) do
            if o.floating then
                hl.dispatch(hl.dsp.window.float({ window = o, action = "unset" }))
                if not movedWin or o.address ~= movedWin.address then
                    unfloatedOther = true
                end
            end
            autoFloated[o.address] = nil
        end
        if unfloatedOther and movedWin and #wins == 2 then
            hl.dispatch(hl.dsp.focus({ window = movedWin }))
            hl.dispatch(hl.dsp.window.swap({ direction = "r" }))
        end
    end
end

local function syncAllNormalWorkspaces(movedWin, closingAddr)
    for _, ws in ipairs(hl.get_workspaces()) do
        if not ws.special then
            syncWorkspace(ws, movedWin, closingAddr)
        end
    end
end

if hostname == "archbtw" and activeLayout == "dwindle" then
hl.on("window.open", function(w)
    local ok, err = pcall(function()
        if not w or not w.workspace then return end
        if w.floating then
            nativeFloating[w.address] = true
            return
        end
        if isIgnoredSmartWindow(w) then return end
        if w.workspace.special then
            floatAndCenter(w)
            return
        end
        syncWorkspace(w.workspace, w, nil)
    end)
    if not ok then
        local f = io.open("/tmp/hypr-autofloat.log", "a")
        if f then f:write(tostring(err) .. "\n"); f:close() end
    end
end)

hl.on("window.move_to_workspace", function(w)
    local ok, err = pcall(function()
        if isIgnoredSmartWindow(w) then return end
        hl.timer(function()
            pcall(function()
                if w.workspace and w.workspace.special then
                    floatAndCenter(w)
                end
                syncAllNormalWorkspaces(w, nil)
            end)
        end, { timeout = 15, type = "oneshot" })
    end)
    if not ok then
        local f = io.open("/tmp/hypr-autofloat.log", "a")
        if f then f:write(tostring(err) .. "\n"); f:close() end
    end
end)

hl.on("window.close", function(w)
    local ok, err = pcall(function()
        if not w then return end
        local addr = w.address
        local wasIgnored = isIgnoredSmartWindow(w)
        autoFloated[addr] = nil
        nativeFloating[addr] = nil
        if wasIgnored then return end
        hl.timer(function()
            pcall(function()
                syncAllNormalWorkspaces(nil, addr)
            end)
        end, { timeout = 15, type = "oneshot" })
    end)
    if not ok then
        local f = io.open("/tmp/hypr-autofloat.log", "a")
        if f then f:write(tostring(err) .. "\n"); f:close() end
    end
end)
end


-----------------------------------
---- SCROLL OVERVIEW PLUGIN    ----
-----------------------------------
local function isScrollOverviewLoaded()
    local ok, plugins = pcall(hl.get_loaded_plugins)
    if not ok or type(plugins) ~= "table" then return false end
    for _, p in ipairs(plugins) do
        if p.name == "scrolloverview" then return true end
    end
    return false
end

local scrollSo = homeDir .. "/.local/lib/hyprland/plugins/scrolloverview.so"
local soFile = io.open(scrollSo, "r")
if soFile then
    soFile:close()
    if readBarState("scrollOverview", true) then
        if not isScrollOverviewLoaded() then
            pcall(hl.plugin.load, scrollSo)
        end
        hl.config({
            plugin = {
                scrolloverview = {
                    gesture_distance = 300,
                    scale            = 0.5,
                    workspace_gap    = 100,
                    layout           = "auto",
                    wallpaper        = 2,
                    wallpaper_layer  = "auto",
                    blur             = true,
                    shadow = {
                        enabled = true,
                        range   = 50,
                    },
                },
            },
        })
    end
end

-----------------------------------
---- HOST-SPECIFIC HARDWARE    ----
-----------------------------------
-- Dynamically loads ~/.config/hypr/hosts/<hostname>.lua
-- (Lua equivalent of `source = ~/.config/hypr/hosts/$(uname -n).conf`)
local home = os.getenv("HOME") or "/home/con"
package.path = home .. "/.config/hypr/?.lua;" .. package.path

local loaded, _ = pcall(require, "hosts." .. hostname)
if not loaded then
    -- Safe fallback monitor configuration if hosts/<hostname>.lua is not created yet
    hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = "auto",
    })
end

