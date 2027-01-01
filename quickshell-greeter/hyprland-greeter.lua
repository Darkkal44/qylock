-- Minimal Hyprland 0.57+ (Lua) configuration for hosting the qylock greetd greeter.
-- Installed to /usr/share/qylock-greeter/hyprland-greeter.lua by greetd.sh.

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 0,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        shadow = {
            enabled = false,
        },
        blur = {
            enabled = false,
        },
    },
    animations = {
        enabled = false,
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },
    input = {
        follow_mouse = 1,
    },
})

-- Emergency exit bind while testing (returns greetd to VT / restarts greeter).
hl.bind("CTRL + ALT + BackSpace", hl.dsp.exit())

-- Run the greeter; if quickshell exits on its own, exit Hyprland cleanly too.
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/share/qylock-greeter/greetd-launch.sh; hyprctl dispatch exit")
end)
