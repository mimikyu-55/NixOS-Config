--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

local monitors = require("config.monitors")

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Default workspaces: 1 on the right monitor, 2 on the left
hl.workspace_rule({ workspace = "1", monitor = monitors.right, default = true })
hl.workspace_rule({ workspace = "2", monitor = monitors.left,  default = true })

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

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Spotify has no working start-minimized flag. Park its first window on a
-- special workspace so it never shows, then close it to the tray so the next
-- open from the tray creates a fresh window on the current workspace.
local spotifyStartHidden = hl.window_rule({
    name  = "spotify-start-hidden",
    match = { class = "^[Ss]potify$" },

    workspace = "special:spotify silent",
})

local spotifyHandled = false

hl.on("window.open", function(w)
    if not spotifyHandled and w.class and w.class:lower() == "spotify" then
        spotifyHandled = true
        spotifyStartHidden:set_enabled(false)
        hl.timer(function()
            hl.dispatch(hl.dsp.window.close({ window = w }))
        end, { timeout = 1000, type = "oneshot" })
    end
end)

-- Discord shows an updater splash even with --start-minimized, which gets
-- tiled and flashes black at login. Park its first window (the splash) on a
-- special workspace, then stop so the real window opens normally from the tray.
-- Only armed at login (not on config reloads), and disarmed after 30s in case
-- no splash appears.
local discordStartHidden = hl.window_rule({
    name  = "discord-start-hidden",
    match = { class = "^discord-ptb$" },

    workspace = "special:discord silent",
})
discordStartHidden:set_enabled(false)

hl.on("hyprland.start", function()
    discordStartHidden:set_enabled(true)
    hl.timer(function()
        discordStartHidden:set_enabled(false)
    end, { timeout = 30000, type = "oneshot" })
end)

hl.on("window.open", function(w)
    if w.class == "discord-ptb" then
        discordStartHidden:set_enabled(false)
    end
end)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
