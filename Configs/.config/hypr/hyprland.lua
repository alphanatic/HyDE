-- Hyprland loads this file when it is started without a config, and it prefers
-- it over hyprland.conf. HyDE loads it too, last, as the override layer below.
-- The block keeps the two apart: hyde.lua sets `hyde` on its first line, so it
-- runs only when this file is the entry point and HyDE has not been loaded.
-- Removing it leaves a session with a cursor and nothing else.
hl.config({
	input = {
		kb_layout = "se",
	},
	render = {
		cm_auto_hdr = 0,
	},
})
hl.window_rule({
    name = "vscode-opaque", -- rule identifier for VS Code
    match = { class = "^(code)$" }, -- VS Code's usual Wayland class name (lowercase "code")
    opacity = "1.0 override 1.0 override", -- forces full opacity, ignoring global transparency
})
hl.window_rule({
    name = "obsidian-opaque", -- rule identifier for Obsidian
    match = { class = "^(md.obsidian.Obsidian)$" }, -- exact class from hyprctl clients output
    opacity = "1.0 override 1.0 override", -- forces full opacity, ignoring global transparency
})
hl.window_rule({
    name = "brave-opaque",
    match = { class = "^(brave-browser)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "lutris-opaque",
    match = { class = "^(lutris)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "steam_app_default-opaque",
    match = { class = "^(steam_app_default)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "spotify-opaque",
    match = { class = "^(Spotify)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "discord-opaque",
    match = { class = "^(discord)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "plex-bin",
    match = { class = "^(Plex)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
name = "steam-opaque",
    match = { class = "^(steam)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "lutris-opaque",
    match = { class = "^(net.lutris.Lutris)$" },
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "vlc-center",
    match = { class = "^(vlc)$" },
    center = true,
})
-- Roblox Studio (Vinegar/Wine on XWayland) only redraws part of its window
-- when tiling resizes or moves it, leaving black areas. Give it workspace 3,
-- float it at one fixed size, and keep its helper windows from taking focus.
hl.workspace_rule({ workspace = "3", monitor = "DP-1" })
hl.window_rule({
    name = "roblox-studio-main",
    match = { class = "^(robloxstudiobeta\\.exe)$", title = ".*Roblox Studio$" },
    workspace = "3",
    float = true,
    size = "2540 1380",
    center = true,
    opacity = "1.0 override 1.0 override",
})
hl.window_rule({
    name = "roblox-studio-helpers",
    match = { class = "^(robloxstudiobeta\\.exe)$", title = "^(RobloxStudio)$" },
    workspace = "3 silent",
    float = true,
})
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    -- syncs Wayland session vars into D-Bus so later-started apps can see them
    hl.exec_cmd("gnome-keyring-daemon --start --components=pkcs11,secrets,ssh")
    -- starts the keyring daemon once, after the session is registered
    hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/xwayland-focus-fix.sh")
    -- gives WoW (Wine/XWayland) keyboard focus whenever Hyprland focuses it
end)
if not hyde then
	local share = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
	local entry = share .. "/hypr/hyde.lua"
	local handle = io.open(entry, "r")
	if not handle then
		error("HyDE is not installed at " .. entry .. ". Run install.sh -r, or point Hyprland at your own config.")
	end
	handle:close()
	dofile(entry)
end

-- Monitor layout: the 1440p screen sits physically left of the 1080p one,
-- so the cursor crosses over from DP-3's left edge.
hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@120",
    position = "0x0",
    scale    = 1,
})
hl.monitor({
    output   = "DP-3",
    mode     = "1920x1080@120",
    position = "2560x0",
    scale    = 1,
})

-- Your Hyprland configuration. HyDE never overwrites this file.
--
-- It loads after HyDE's own binds, so settings here take precedence. Replacing
-- a bind needs more than that: see below. HyDE's defaults live in
-- ~/.local/share/hypr/lua/ and are overwritten on every update, so edits there
-- do not survive.
--
-- Adding a keybind:
--
--     hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(hyde.sh.gamelauncher()), {
--         description = "[Utilities] game launcher",
--     })
--
-- Replacing one of HyDE's: bind the same combination again and yours takes
-- over, but copy its flags across as well. A bind counts as the same one only
-- when its flags match, and `description` is not a flag — miss one and both
-- binds stay live on that combination. Copy the whole options table from
-- ~/.local/share/hypr/lua/key_binds.lua and change only what you need:
--
--     hl.bind("F9", hl.dsp.exec_cmd(hyde.sh.volumecontrol("-o", "m")), {
--         locked = true,
--         description = "[Hardware Controls|Audio] un/mute output",
--     })
--
-- Press SUPER + / to see what is actually loaded, your own binds included.
-- The full reference is KEYBINDINGS.md in the HyDE repository.
--
-- Other Lua files next to this one can be pulled in with require("name").

-- Left click also gives keyboard focus to the window under the cursor, as a
-- backup for focus-follows-mouse, which Wine/XWayland games sometimes miss.
-- non_consuming: the click still reaches the window as normal.
hl.bind("mouse:272", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/focus-under-cursor.sh"), {
    non_consuming = true,
    description = "[Window] focus window under cursor on click",
})
