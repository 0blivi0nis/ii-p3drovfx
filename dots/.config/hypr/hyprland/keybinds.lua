-- Stock keybinds. This file is replaced on every update: put your own binds in
-- custom/keybinds.lua, which loads after it.
--
-- The pattern: Super goes somewhere. Shift sends the focused window there and you stay;
-- Alt takes the window there and you go with it. Ctrl means "monitor" instead of
-- "workspace". So Super+3 goes to workspace 3, Super+Shift+3 sends the window there,
-- Super+Alt+3 takes it there, and Super+Ctrl+→ / Super+Ctrl+Shift+→ / Super+Ctrl+Alt+→
-- do the same with the monitor on the right.
--
-- How the cheatsheet reads this file (quickshell scripts/hyprland/get_keybinds.py):
--   --##! Name       starts a cheatsheet section; sections are listed in file order
--   --# Text         a plain comment naming a group of binds inside a section
--   --#/# bind = ... documents binds made in loops or by the shell, for the cheatsheet only
--   description      only binds with a description are listed in the cheatsheet; the Welcome
--                    pages find binds by description, so keep those strings stable
--   -- # [hidden]    after a bind: keep it out of Settings -> Hyprland -> Shortcuts
--
-- hl.bind is additive: every bind on a key fires. Shell actions are paired with a fallback
-- for when the shell is down (`qsIsAlive || ...`); keep each pair together, shell first.

require("hyprland.lib")
require("hyprland.variables")
if is_file_exists(HOME .. "/.config/hypr/custom/variables.lua") then
    require("custom.variables")
end

local qsScripts = "$HOME/.config/quickshell/$qsConfig/scripts"
local hyprScripts = "$HOME/.config/hypr/hyprland/scripts"
local qsIpcCall = "qs -c $qsConfig ipc call"
local qsIsAlive = qsIpcCall .. " TEST_ALIVE"


--##! Launcher
--# Search: Super+Space. A Super tap does nothing, so search never opens by accident
hl.bind("SUPER + Space", hl.dsp.global("quickshell:searchOnlyToggle"), { description = "Shell: Open search only" })
hl.bind("SUPER + Space", hl.dsp.exec_cmd(qsIsAlive .. " || pkill fuzzel || fuzzel"))
-- To open search on a Super tap instead, uncomment these. They are release binds: since
-- Hyprland 0.57 a plain "SUPER + SUPER_L" bind fires on the press and always delivers its
-- release, even after Super+A. A release bind is shadowed by any key pressed in between,
-- so only a lone tap reaches it.
-- hl.bind("SUPER + SUPER_L", hl.dsp.global("quickshell:searchToggleRelease"), { release = true, description = "Shell: Toggle search" })
-- hl.bind("SUPER + SUPER_R", hl.dsp.global("quickshell:searchToggleRelease"), { release = true })
--# Workspace numbers: shown while Super is held
hl.bind("SUPER_L", hl.dsp.global("quickshell:workspaceNumber"), { ignore_mods = true, transparent = true })
hl.bind("SUPER_R", hl.dsp.global("quickshell:workspaceNumber"), { ignore_mods = true, transparent = true })
hl.bind("SUPER_L", hl.dsp.global("quickshell:workspaceNumber"), { ignore_mods = true, transparent = true, release = true })
hl.bind("SUPER_R", hl.dsp.global("quickshell:workspaceNumber"), { ignore_mods = true, transparent = true, release = true })
--# Overview and commands
hl.bind("SUPER + Tab", hl.dsp.global("quickshell:overviewWorkspacesToggle"), { description = "Shell: Toggle overview" })
hl.bind("SUPER + SHIFT + Space", hl.dsp.global("quickshell:overviewCommandsOpen"),
    { description = "Shell: Open Search commands" })
--# App list (fuzzel), also while the shell is running
hl.bind("SUPER + SHIFT + grave", hl.dsp.exec_cmd("pkill fuzzel || fuzzel"), { description = "App: Launcher (fuzzel)" })
--# Clipboard history and emoji search
hl.bind("SUPER + V", hl.dsp.global("quickshell:overviewClipboardToggle"))
hl.bind("SUPER + V", hl.dsp.exec_cmd(
    qsIsAlive .. " || pkill fuzzel || cliphist list | fuzzel --match-mode fzf --dmenu | cliphist decode | wl-copy"),
    { description = "Utilities: Clipboard history >> clipboard" })
hl.bind("SUPER + Period", hl.dsp.global("quickshell:overviewEmojiToggle"))
hl.bind("SUPER + Period", hl.dsp.exec_cmd(
    qsIsAlive .. " || pkill fuzzel || " .. hyprScripts .. "/fuzzel-emoji.sh copy"),
    { description = "Utilities: Emoji >> clipboard" })


--##! Apps
hl.bind("SUPER + Return", hl.dsp.exec_cmd(terminal), { description = "App: Terminal" })
hl.bind("SUPER + T", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + SHIFT + Return", hl.dsp.exec_cmd(altTerminal), { description = "App: Alt terminal" })
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager), { description = "App: File manager" })
hl.bind("SUPER + W", hl.dsp.exec_cmd(browser), { description = "App: Browser" })
hl.bind("SUPER + C", hl.dsp.exec_cmd(codeEditor), { description = "App: Code editor" })
hl.bind("SUPER + O", hl.dsp.exec_cmd(officeSoftware), { description = "App: Office software" })
hl.bind("SUPER + X", hl.dsp.exec_cmd(textEditor), { description = "App: Text editor" })
hl.bind("CTRL + SUPER + V", hl.dsp.exec_cmd(volumeMixer), { description = "App: Volume mixer" })
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(taskManager), { description = "App: Task manager" })
hl.bind("SUPER + I", hl.dsp.global("quickshell:settingsToggle"), { description = "App: Settings app" })


--##! Window
--# Close
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Window: Close" })
hl.bind("SUPER + SHIFT + ALT + Q", hl.dsp.exec_cmd("hyprctl kill"), { description = "Window: Forcefully zap a window" })
hl.bind("SUPER + SHIFT + CTRL + Q", hl.dsp.global("quickshell:reopenClosedWindow"),
    { description = "Window: Reopen the last closed window" })
-- hl.bind("ALT + F4",
--     function() hl.exec_cmd(
--         "notify-send \"Wrong close keybind\" \"Super+Q to close. Use Alt+F4 for Windows VMs\" -a Hyprland") end,
--     { non_consuming = true })

--# Focus and move inside the workspace
--#/# bind = SUPER, ←/↑/→/↓,, # Focus in direction
--#/# bind = SUPER + SHIFT, ←/↑/→/↓,, # Move in direction
for key, dir in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
    hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

--# Mouse: Super + left or middle drag moves, Super + right drag resizes. The tiling
--# assistant hears about the drag too, so its zone overlay knows a window is being dragged
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Window: Move" })
hl.bind("SUPER + mouse:272", hl.dsp.global("quickshell:tilingDragMove"))   -- # [hidden]
hl.bind("SUPER + mouse:274", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:274", hl.dsp.global("quickshell:tilingDragMove"))   -- # [hidden]
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Window: Resize" })
hl.bind("SUPER + mouse:273", hl.dsp.global("quickshell:tilingDragResize")) -- # [hidden]

--# Resize mode: Super+R, then arrows (Shift: bigger steps); Esc, Enter or Super+R leaves
hl.bind("SUPER + R", function()
    hl.dispatch(hl.dsp.submap("resize"))
    hl.dispatch(hl.dsp.exec_cmd(
        "notify-send 'Resize mode' 'Arrows resize, Shift+arrows in bigger steps. Esc, Enter or Super+R to leave' -a 'Hyprland' -t 3000"))
end, { description = "Window: Resize mode" })
hl.define_submap("resize", function()
    local steps = { Left = { -20, 0 }, Right = { 20, 0 }, Up = { 0, -20 }, Down = { 0, 20 } }
    for key, step in pairs(steps) do
        hl.bind(key, hl.dsp.window.resize({ x = step[1], y = step[2], relative = true }), { repeating = true })
        hl.bind("SHIFT + " .. key, hl.dsp.window.resize({ x = step[1] * 5, y = step[2] * 5, relative = true }),
            { repeating = true })
    end
    hl.bind("Escape", hl.dsp.submap("reset"))
    hl.bind("Return", hl.dsp.submap("reset"))
    hl.bind("SUPER + R", hl.dsp.submap("reset"))
end)

--# Window switcher: bound at runtime by the shell (services/WindowSwitcher.qml) while
--# Settings > Windows > Window switcher is on, so it is documented here only
--#/# bind = ALT, Tab,, # Switch windows (hold Alt, Tab to cycle)
--#/# bind = ALT + SHIFT, Tab,, # Switch windows backwards
--#/# bind = ALT, grave,, # Switch between this app's windows (the key above Tab)

--# Tiling assistant: walk the focused window through the tiling zones, leaving
--# the move-in-direction above to Hyprland's own layout
--#/# bind = SUPER + ALT, ←/↑/→/↓,, # Quick-tile in direction (again at the edge to untile)
for i = 1, 4 do
    local arrowkey = { "Left", "Right", "Up", "Down" }
    hl.bind("SUPER + ALT + " .. arrowkey[i], hl.dsp.global("quickshell:tilingTile" .. arrowkey[i]))
end
--# Tiling assistant: swap the focused monitor between zone layouts without
--# opening settings
--#/# bind = SUPER + ALT, Tab,, # Next tiling layout
hl.bind("SUPER + ALT + Tab", hl.dsp.global("quickshell:tilingLayoutCycle"))
--#/# bind = SUPER + ALT + SHIFT, Tab,, # Previous tiling layout
hl.bind("SUPER + ALT + SHIFT + Tab", hl.dsp.global("quickshell:tilingLayoutCyclePrev"))
--# Tiling engine: step through dwindle, master, scrolling, rows and monocle (layoutCycle in
--# variables.lua). The shell shows where you landed; the choice survives reloads (hyprland/lib)
hl.bind("CTRL + SUPER + Tab", function() cycle_layout(1) end, { description = "Window: Next tiling engine" })
hl.bind("CTRL + SUPER + SHIFT + Tab", function() cycle_layout(-1) end, { description = "Window: Previous tiling engine" })

--# Split ratio
--#/# binde = SUPER, ;/',, # Adjust split ratio
hl.bind("SUPER + Semicolon", hl.dsp.layout("splitratio -0.1"), { repeating = true })
hl.bind("SUPER + Apostrophe", hl.dsp.layout("splitratio +0.1"), { repeating = true })

--# Floating, fullscreen and pinning
hl.bind("SUPER + ALT + Space", hl.dsp.window.float({ action = "toggle" }), { description = "Window: Float/Tile" })
hl.bind("SUPER + D", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }),
    { description = "Window: Maximize" })
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }),
    { description = "Window: Fullscreen" })
hl.bind("SUPER + ALT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 3, action = "toggle" }),
    { description = "Window: Fullscreen spoof" })
hl.bind("SUPER + P", hl.dsp.window.pin(), { description = "Window: Pin" })
--# Shrink the focused window to 640x480
hl.bind("CTRL + SUPER + Backslash", hl.dsp.window.resize({ x = 640, y = 480 }))


--##! Workspace
--# By number. Raw keycodes, because some keyboard layouts register number keys as
--# different chars; the codes can be verified with `wev`
--#/# bind = SUPER, Hash,, # Focus workspace (1, 2, 3,...)
--#/# bind = SUPER + SHIFT, Hash,, # Send window to workspace, stay (1, 2, 3,...)
--#/# bind = SUPER + ALT, Hash,, # Take window to workspace, follow (1, 2, 3,...)
local numberKeys = {
    { 10, 11, 12, 13, 14, 15, 16, 17, 18, 19 }, -- number row
    { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }, -- keypad
}
for _, codes in ipairs(numberKeys) do
    for i = 1, 10 do
        local key = "code:" .. codes[i]
        hl.bind("SUPER + " .. key, function()
            hl.dispatch(hl.dsp.focus({ workspace = workspace_in_group(i) }))
        end)
        hl.bind("SUPER + SHIFT + " .. key, function()
            hl.dispatch(hl.dsp.window.move({ workspace = workspace_in_group(i), follow = false }))
        end)
        hl.bind("SUPER + ALT + " .. key, function()
            hl.dispatch(hl.dsp.window.move({ workspace = workspace_in_group(i) }))
        end)
    end
end

--# Previous / next: PgUp/PgDn, the wheel and [ / ] all do the same
--#/# bind = SUPER, Page_↑/↓ [ ] Scroll,, # Previous/next workspace
--#/# bind = SUPER + SHIFT, Page_↑/↓ [ ] Scroll,, # Send window to previous/next workspace, stay
--#/# bind = SUPER + ALT, Page_↑/↓ [ ] Scroll,, # Take window to previous/next workspace, follow
local prevNextKeys = { { "Page_Up", "Page_Down" }, { "mouse_up", "mouse_down" }, { "BracketLeft", "BracketRight" } }
for _, pair in ipairs(prevNextKeys) do
    for i, delta in ipairs({ "-1", "+1" }) do
        hl.bind("SUPER + " .. pair[i], hl.dsp.focus({ workspace = delta }))
        hl.bind("SUPER + SHIFT + " .. pair[i], hl.dsp.window.move({ workspace = delta, follow = false }))
        hl.bind("SUPER + ALT + " .. pair[i], hl.dsp.window.move({ workspace = delta }))
    end
end
--# Workspace groups (1-10, 11-20, ...): the same slot one group over
--#/# bind = SUPER + CTRL, Page_↑/↓,, # Previous/next workspace group
hl.bind("CTRL + SUPER + Page_Up", hl.dsp.focus({ workspace = "r-" .. tostring(workspaceGroupSize) }))
hl.bind("CTRL + SUPER + Page_Down", hl.dsp.focus({ workspace = "r+" .. tostring(workspaceGroupSize) }))

--# Arrange: close gaps, or insert an empty workspace and go to it, shifting the ones in
--# the way up by one; SUPER+ALT also takes the focused window along
hl.bind("CTRL + SUPER + C", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger"),
    { description = "Workspaces: Close gaps (renumber into 1..N)" })
hl.bind("CTRL + SUPER + I", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=after"),
    { description = "Workspaces: Insert empty workspace after current" })
hl.bind("CTRL + SUPER + SHIFT + I", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=before"),
    { description = "Workspaces: Insert empty workspace before current" })
hl.bind("CTRL + SUPER + Home", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=first"),
    { description = "Workspaces: Insert empty workspace first" })
hl.bind("SUPER + ALT + I", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=after --take"),
    { description = "Window: Send to new workspace after current" })
hl.bind("SUPER + ALT + SHIFT + I", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=before --take"),
    { description = "Window: Send to new workspace before current" })
hl.bind("SUPER + ALT + Home", hl.dsp.exec_cmd(qsScripts .. "/hyprland/workspace_arranger --insert=first --take"),
    { description = "Window: Send to new workspace first" })

--# Scratchpad (the special workspace): Super+S shows or hides it, Super+Shift+S sends the
--# focused window there, or brings it back out to the monitor's workspace
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("special"), { description = "Workspace: Toggle scratchpad" })
hl.bind("SUPER + mouse:275", hl.dsp.workspace.toggle_special("special"))
hl.bind("SUPER + SHIFT + S", function()
    local w = hl.get_active_window()
    if not w then return end
    local ws = w.workspace and w.workspace.name or ""
    if ws:sub(1, 8) == "special:" then
        local mon = hl.get_active_monitor()
        if mon and mon.active_workspace then
            hl.dispatch(hl.dsp.window.move({ workspace = mon.active_workspace }))
        end
    else
        hl.dispatch(hl.dsp.window.move({ workspace = "special:special", follow = false }))
    end
end, { description = "Window: Toggle scratchpad" })

--# Drop-down terminal: Super+` shows or hides a terminal that starts the first time it opens
hl.workspace_rule({ workspace = "special:term", on_created_empty = terminal })
hl.bind("SUPER + grave", hl.dsp.workspace.toggle_special("term"), { description = "Workspace: Drop-down terminal" })


--##! Monitor
--# Super+Ctrl focuses a monitor; add Shift to send the window there, Alt to take it there.
--# The helpers live in hyprland/lib and do nothing when no monitor lies that way
--#/# bind = SUPER + CTRL, ←/↑/→/↓,, # Focus the monitor in that direction
--#/# bind = SUPER + CTRL + SHIFT, ←/↑/→/↓,, # Send window to that monitor, stay
--#/# bind = SUPER + CTRL + ALT, ←/↑/→/↓,, # Take window to that monitor, follow
--#/# bind = SUPER + CTRL + ALT + SHIFT, ←/→,, # Move the whole workspace to that monitor
for key, dir in pairs({ Left = "l", Right = "r", Up = "u", Down = "d" }) do
    hl.bind("CTRL + SUPER + " .. key, function() focus_monitor_dir(dir) end)
    hl.bind("CTRL + SUPER + SHIFT + " .. key, function() move_window_to_monitor_dir(dir, false) end)
    hl.bind("CTRL + SUPER + ALT + " .. key, function() move_window_to_monitor_dir(dir, true) end)
end
for key, dir in pairs({ Left = "l", Right = "r" }) do
    hl.bind("CTRL + SUPER + ALT + SHIFT + " .. key, function() move_workspace_to_monitor_dir(dir) end)
end


--##! Bar & panels
hl.bind("SUPER + ALT + J", hl.dsp.global("quickshell:barToggle"), { description = "Shell: Toggle bar" })
hl.bind("SUPER + B", hl.dsp.global("quickshell:sidebarLeftToggle"), { description = "Shell: Toggle left sidebar" })
hl.bind("SUPER + ALT + B", hl.dsp.global("quickshell:sidebarLeftToggleDetach"))
hl.bind("SUPER + N", hl.dsp.global("quickshell:sidebarRightToggle"), { description = "Shell: Toggle right sidebar" })
hl.bind("SUPER + G", hl.dsp.global("quickshell:overlayToggle"), { description = "Shell: Toggle widget overlay" })
hl.bind("SUPER + SHIFT + E", hl.dsp.global("quickshell:editModeToggle"), { description = "Shell: Edit desktop layout" })
hl.bind("CTRL + SUPER + P", hl.dsp.global("quickshell:panelFamilyCycle"), { description = "Shell: Cycle panel family" })


--##! Modules
hl.bind("SUPER + Slash", hl.dsp.global("quickshell:cheatsheetToggle"), { description = "Shell: Toggle cheatsheet" })
hl.bind("SHIFT + SUPER + ALT + Slash", hl.dsp.exec_cmd("qs -c ii ipc call welcome toggle"), { description = "Shell: Toggle welcome" })
-- Super+Shift+N is already Next track (Media). The notes keep the same letter
-- with the other modifier rather than moving to a key nobody would guess.
hl.bind("SUPER + ALT + N", hl.dsp.global("quickshell:notesToggle"), { description = "Shell: Toggle notes" })
hl.bind("SUPER + ALT + T", hl.dsp.global("quickshell:clockToggle"), { description = "Shell: Toggle clock" })
hl.bind("SUPER + ALT + E", hl.dsp.global("quickshell:easyEffectsToggle"), { description = "Shell: Toggle EasyEffects" })
hl.bind("SUPER + U", hl.dsp.global("quickshell:usageToggle"), { description = "Shell: Toggle app usage stats" })
hl.bind("SUPER + Y", hl.dsp.global("quickshell:modesToggle"), { description = "Shell: Toggle modes & routines" })
hl.bind("SUPER + ALT + H", hl.dsp.global("quickshell:healthToggle"), { description = "Shell: Toggle System Health" })


--##! Media
--# Shell
hl.bind("SUPER + M", hl.dsp.global("quickshell:mediaModeToggle"), { locked = true, description = "Shell: Toggle media mode" })
hl.bind("SUPER + Z", hl.dsp.global("quickshell:mediaControlsToggle"), { description = "Shell: Toggle media controls" })
--# Playback
local mediaNextCommand =
"playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`"
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true, description = "Misc: Play/pause media" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd(mediaNextCommand), { locked = true, description = "Misc: Next track" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(mediaNextCommand), { locked = true })
hl.bind("SUPER + SHIFT + ALT + mouse:276", hl.dsp.exec_cmd(mediaNextCommand))
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Misc: Previous track" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("SUPER + SHIFT + ALT + mouse:275", hl.dsp.exec_cmd("playerctl previous"))
--# Volume
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),
    { locked = true, repeating = true })
hl.bind("SUPER + SHIFT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"),
    { locked = true, description = "Misc: Toggle mute" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"), { locked = true })
--# Microphone
hl.bind("SUPER + ALT + M", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"),
    { locked = true, description = "Misc: Toggle mic" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })
hl.bind("ALT + XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })


--##! Screen & input
--# Keyboard
hl.bind("SUPER + K", hl.dsp.global("quickshell:oskToggle"), { description = "Shell: Toggle on-screen keyboard" })
hl.bind("SUPER + SHIFT + D", hl.dsp.global("quickshell:dictationToggle"), { description = "Shell: Toggle dictation" })
hl.bind("CTRL + SUPER + Space", hl.dsp.exec_cmd("hyprctl switchxkblayout all next"), { description = "Switch keyboard layout" })
-- Caps Lock / Num Lock pills, on release: xkb turns a lock off only when the second press
-- is released, so the state is read then. The keys still reach apps (non-consuming).
hl.bind("Caps_Lock", hl.dsp.global("quickshell:osdCapsLock"),
    { non_consuming = true, ignore_mods = true, release = true }) -- # [hidden]
hl.bind("Num_Lock", hl.dsp.global("quickshell:osdNumLock"),
    { non_consuming = true, ignore_mods = true, release = true }) -- # [hidden]

--# Touchpad keys, with an OSD pill. Some laptops send the toggle with Ctrl+Super held.
-- hl.bind("XF86TouchpadToggle", hl.dsp.exec_cmd(hyprScripts .. "/touchpad-toggle.sh"),
--     { locked = true, ignore_mods = true, description = "Input: Toggle touchpad" })
-- hl.bind("XF86TouchpadOn", hl.dsp.exec_cmd(hyprScripts .. "/touchpad-toggle.sh on"),
--     { locked = true, ignore_mods = true }) -- # [hidden]
-- hl.bind("XF86TouchpadOff", hl.dsp.exec_cmd(hyprScripts .. "/touchpad-toggle.sh off"),
--     { locked = true, ignore_mods = true }) -- # [hidden]

--# Brightness
-- The keys write the backlight themselves, so they still work while the shell reloads or is
-- down; the shell watches the backlight for its OSD. See the script's header.
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(qsScripts .. "/brightness/brightness-key.sh up"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(qsScripts .. "/brightness/brightness-key.sh down"),
    { locked = true, repeating = true })

--# Displays
hl.bind("SUPER + ALT + P", hl.dsp.global("quickshell:displayModesToggle"),
    { description = "Utilities: Display modes (extend, duplicate, single screen)" })
-- Toggle the Always On Display (OLED saver) on the focused monitor
hl.bind("SUPER + ALT + O", hl.dsp.global("quickshell:oledSaverToggle"),
    { locked = true, description = "Utilities: Toggle Always On Display" })

--# Zoom
local function zoomfunction(value)
    local zoomvalue = hl.get_config("cursor:zoom_factor")
    if (zoomvalue + value) > 3.0 then
        hl.config({ cursor = { zoom_factor = 3.0 } })
    elseif (zoomvalue + value) < 1.0 then
        hl.config({ cursor = { zoom_factor = 1.0 } })
    else
        hl.config({ cursor = { zoom_factor = zoomvalue + value } })
    end
end
hl.bind("SUPER + Minus", function() zoomfunction(-0.3) end, { repeating = true, description = "Misc: Zoom out" })
hl.bind("SUPER + Equal", function() zoomfunction(0.3) end, { repeating = true, description = "Misc: Zoom in" })
--# Zoom with keypad
hl.bind("SUPER + code:82", function() zoomfunction(-0.3) end, { repeating = true })
hl.bind("SUPER + code:86", function() zoomfunction(0.3) end, { repeating = true })


--##! Screenshot & recording
--# Region: Print or Super+Alt+S
local snipFallback = qsIsAlive .. " || pidof slurp || hyprshot --freeze --clipboard-only --mode region --silent"
hl.bind("Print", hl.dsp.global("quickshell:regionScreenshot"), { description = "Utilities: Screen snip" })
hl.bind("Print", hl.dsp.exec_cmd(snipFallback))
hl.bind("SUPER + ALT + S", hl.dsp.global("quickshell:regionScreenshot"))
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd(snipFallback))
--# Whole screen: Shift+Print to the clipboard, Ctrl+Print to a file as well
local grimhyprctl = "grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\""
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(grimhyprctl .. " - | wl-copy"),
    { locked = true, description = "Utilities: Screenshot >> clipboard" })
hl.bind("CTRL + Print", hl.dsp.exec_cmd(
    "mkdir -p $(xdg-user-dir PICTURES)/Screenshots && " ..
    grimhyprctl .. " $(xdg-user-dir PICTURES)/Screenshots/Screenshot_\"$(date '+%Y-%m-%d_%H.%M.%S')\".png"
), { locked = true, non_consuming = true, description = "Utilities: Screenshot >> clipboard & file" })
hl.bind("CTRL + Print", hl.dsp.exec_cmd(grimhyprctl .. " - | wl-copy"), { locked = true, non_consuming = true })

--# Recording
hl.bind("SUPER + ALT + R", hl.dsp.global("quickshell:regionRecord"),
    { locked = true, description = "Utilities: Record region (no sound)" })
hl.bind("SUPER + ALT + R", hl.dsp.exec_cmd(qsIsAlive .. " || " .. qsScripts .. "/videos/record.sh"), { locked = true })
hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd(qsScripts .. "/videos/record.sh --fullscreen"), { locked = true })
hl.bind("SUPER + SHIFT + ALT + R", hl.dsp.exec_cmd(qsScripts .. "/videos/record.sh --fullscreen --sound"),
    { locked = true, description = "Utilities: Record screen (with sound)" })

--# Video editor
hl.bind("SUPER + SHIFT + V", hl.dsp.global("quickshell:videoEditorToggle"),
    { description = "Utilities: Video editor" })


--##! Tools
--# Google Lens
hl.bind("SUPER + ALT + A", hl.dsp.global("quickshell:regionSearch"), { description = "Utilities: Google Lens" })
hl.bind("SUPER + ALT + A", hl.dsp.exec_cmd(qsIsAlive .. " || pidof slurp || " .. hyprScripts .. "/snip_to_search.sh"))
--# OCR and translation
hl.bind("SUPER + ALT + X", hl.dsp.global("quickshell:regionOcr"),
    { description = "Utilities: Character recognition >> clipboard" })
hl.bind("SUPER + ALT + X", hl.dsp.exec_cmd(
    qsIsAlive ..
    " || pidof slurp || grim -g \"$(slurp $SLURP_ARGS)\" \"/tmp/ocr_image.png\" && tesseract \"/tmp/ocr_image.png\" stdout -l $(tesseract --list-langs | awk 'NR>1{print $1}' | paste -sd+) | wl-copy && rm \"/tmp/ocr_image.png\""
))
hl.bind("SUPER + SHIFT + T", hl.dsp.global("quickshell:screenTranslate"),
    { description = "Utilities: Translate screen content" })
--# Color picker
hl.bind("SUPER + ALT + C", hl.dsp.global("quickshell:colorPickerLaunch"),
    { description = "Utilities: Pick color #RRGGBB >> clipboard" })
hl.bind("SUPER + ALT + C",
    hl.dsp.exec_cmd(qsIpcCall .. " colorPickerLaunch trigger || hyprpicker -a"))
--# Live draw (annotate the screen over every app)
hl.bind("SUPER + ALT + D", hl.dsp.global("quickshell:liveDrawToggle"),
    { description = "Utilities: Draw on screen" })
--# AI (requires a running ollama model)
hl.bind("SUPER + SHIFT + ALT + mouse:273", hl.dsp.exec_cmd(hyprScripts .. "/ai/primary-buffer-query.sh"),
    { description = "Utilities: Generate AI summary for selected text" })


--##! Appearance
hl.bind("SUPER + Comma", hl.dsp.global("quickshell:wallpaperSelectorToggle"),
    { description = "Shell: Toggle wallpaper selector" })
hl.bind("SUPER + Comma", hl.dsp.exec_cmd(qsIsAlive .. " || " .. qsScripts .. "/colors/switchwall.sh"))
-- Off by default; uncomment to bind them
-- hl.bind("CTRL + SUPER + ALT + T", hl.dsp.global("quickshell:wallpaperSelectorRandom"),
--     { description = "Shell: Select random wallpaper" })
-- hl.bind("CTRL + SUPER + SHIFT + D", hl.dsp.global("quickshell:toggleLightDark"),
--     { description = "Shell: Toggle light/dark mode" })


--##! Session
--# Session menu, lock and power
hl.bind("CTRL + ALT + Delete", hl.dsp.global("quickshell:sessionToggle"), { description = "Shell: Toggle session menu" })
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd(qsIsAlive .. " || pkill wlogout || wlogout -p layer-shell"))
hl.bind("SUPER + L", hl.dsp.exec_cmd(qsIpcCall .. " lock activate; loginctl lock-session"), { description = "Misc: Lock" })
hl.bind("SUPER + SHIFT + L", hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"),
    { locked = true, description = "Misc: Suspend system" }) -- Sleep
-- hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("systemctl suspend || loginctl suspend"), {locked = true} ) -- # [hidden] Suspend when laptop lid is closed, uncomment if for whatever reason it's not the default behavior
hl.bind("CTRL + SHIFT + ALT + SUPER + Delete", hl.dsp.exec_cmd("systemctl poweroff || loginctl poweroff"),
    { description = "Misc: Shutdown" }) -- # [hidden] Power off

--# Restart the shell
-- `qs kill` is the only shutdown that also takes the shell's child processes
-- down with it, and it returns once the instance is really gone; killall is
-- kept for an instance too wedged to answer over IPC. MALLOC_CONF and the guard:
-- see execs.lua.
hl.bind("CTRL + SUPER + R",
    hl.dsp.exec_cmd("killall ydotool; qs kill -c $qsConfig || killall qs quickshell 2>/dev/null; "
        .. "g=" .. qsScripts .. "/quickshell-guard/qs-guard.sh; "
        .. "if [ -x \"$g\" ]; then MALLOC_CONF=narenas:1 setsid -f \"$g\" -c $qsConfig; "
        .. "else MALLOC_CONF=narenas:1 qs -c $qsConfig & fi"),
    { description = "Shell: Restart widgets" })

--# Virtual machine passthrough: SUPER+ALT+F1 turns every other bind off, and again back on
hl.define_submap("virtual-machine", function()
    hl.bind("SUPER + ALT + F1", function()
        local currentsubmap = hl.get_current_submap()
        if currentsubmap == "virtual-machine" then
            hl.dispatch(hl.dsp.exec_cmd(
            "notify-send 'Exited Virtual Machine submap' 'Keybinds re-enabled' -a 'Hyprland'"))
            hl.dispatch(hl.dsp.submap("reset"))
        elseif currentsubmap == "" then
            hl.dispatch(hl.dsp.exec_cmd(
            "notify-send 'Entered Virtual Machine submap' 'Keybinds disabled. hit SUPER+ALT+F1 to escape' -a 'Hyprland'"))
            hl.dispatch(hl.dsp.submap("virtual-machine"))
        end
    end, { submap_universal = true })
end)


--##! Testing
--# Test notifications
hl.bind("SUPER + ALT + F11",
    hl.dsp.exec_cmd(
    "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | shuf -n 1); ACTION=$(notify-send \"Test notification with body image\" \"This notification should contain your user account <b>image</b> and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>. Oh and here is a random image in your Pictures folder: <img src=\\\"$RANDOM_IMAGE\\\" alt=\\\"Testing image\\\"/>\" -a \"Hyprland\" -p -h \"string:image-path:/var/lib/AccountsService/icons/$USER\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Open the random image\" -A \"action3=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"; [[ $ACTION == *action2 ]] && xdg-open \"$RANDOM_IMAGE\"'")
) -- # [hidden]
hl.bind("SUPER + ALT + F12",
    hl.dsp.exec_cmd(
    "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | shuf -n 1); ACTION=$(notify-send \"Test notification\" \"This notification should contain a random image in your <b>Pictures</b> folder and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>.\n<i>Flick right to dismiss!</i>\" -a \"Discord (fake)\" -p -h \"string:image-path:$RANDOM_IMAGE\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"'")
) -- # [hidden]
hl.bind("SUPER + ALT + Equal",
    hl.dsp.exec_cmd("notify-send 'Urgent notification' 'Ah hell no' -u critical -a 'Hyprland keybind'")) -- # [hidden]
