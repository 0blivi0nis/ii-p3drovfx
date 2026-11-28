HOME = os.getenv("HOME")

function is_file_exists(name)
   local f = io.open(name, "r")
   if f ~= nil then
      io.close(f)
      return true
   else
      return false
   end
end

function create_if_not_exists(path)
   if not is_file_exists(path) then
      os.execute("mkdir -p \"$(dirname \"" .. path .. "\")\"")
      os.execute("echo '-- This file will not be overwritten across dots-hyprland updates.\n-- The file name is for the sake of organization and does not matter\n-- See the corresponding files in ~/.config/hypr/hyprland for examples' > \"" .. path .. "\"")
      return true
   end
   return false
end

function workspace_in_group(i)
    local active_ws = hl.get_active_workspace()
    local curr = active_ws and active_ws.id or 1
    local newVal = math.floor((curr - 1) / workspaceGroupSize) * workspaceGroupSize + i
    -- hl.notification.create({ text = "curr " .. curr .. " floor " .. math.floor(curr / 10) .. " new " .. newVal, duration = 5000 })
    return newVal
end

-- Monitors in a direction, for the Super+Ctrl family of keybinds. Hyprland's window.move has
-- no monitor target, so a window reaches another monitor by moving to that monitor's active
-- workspace. Every helper does nothing when no monitor lies that way.
-- A monitor's box in layout coordinates (Hyprland reports the mode size; scale shrinks it).
local function monitor_box(mon)
    local scale = (mon.scale and mon.scale > 0) and mon.scale or 1
    local x, y = mon.x or 0, mon.y or 0
    return { left = x, top = y, right = x + (mon.width or 0) / scale, bottom = y + (mon.height or 0) / scale }
end

-- The monitor that lies entirely past the active one's edge in that direction (l, r, u, d).
-- Of several, one that shares a stretch of that edge wins, then the nearest.
function monitor_in_direction(dir)
    local current = hl.get_active_monitor()
    if not current then return nil end
    local c = monitor_box(current)
    local best, best_score = nil, nil
    for _, mon in ipairs(hl.get_monitors() or {}) do
        if mon.name ~= current.name and mon.enabled ~= false and not mon.is_mirror then
            local m = monitor_box(mon)
            local gap, lo, hi, mlo, mhi
            if dir == "r" then gap, lo, hi, mlo, mhi = m.left - c.right, c.top, c.bottom, m.top, m.bottom
            elseif dir == "l" then gap, lo, hi, mlo, mhi = c.left - m.right, c.top, c.bottom, m.top, m.bottom
            elseif dir == "d" then gap, lo, hi, mlo, mhi = m.top - c.bottom, c.left, c.right, m.left, m.right
            elseif dir == "u" then gap, lo, hi, mlo, mhi = c.top - m.bottom, c.left, c.right, m.left, m.right
            else return nil end
            if gap >= -1 then
                local apart = math.max(0, mlo - hi, lo - mhi) -- 0 when the edges overlap
                local score = apart * 4 + math.max(gap, 0)
                if not best_score or score < best_score then
                    best, best_score = mon, score
                end
            end
        end
    end
    return best
end

function focus_monitor_dir(dir)
    local target = monitor_in_direction(dir)
    if target then hl.dispatch(hl.dsp.focus({ monitor = target.name })) end
end

-- follow = false leaves focus where it is (the window is sent), true goes with the window.
function move_window_to_monitor_dir(dir, follow)
    local target = monitor_in_direction(dir)
    if not target or not target.active_workspace or not hl.get_active_window() then return end
    if follow then
        hl.dispatch(hl.dsp.window.move({ workspace = target.active_workspace }))
    else
        hl.dispatch(hl.dsp.window.move({ workspace = target.active_workspace, follow = false }))
    end
end

function move_workspace_to_monitor_dir(dir)
    local target = monitor_in_direction(dir)
    if target then hl.dispatch(hl.dsp.workspace.move({ monitor = target.name })) end
end

-- The layout keybind's choice lives in a plain state file, not in a config file: writing a
-- config file makes Hyprland reload, and a reload while Super is still held loses the Super
-- release, which strands the shell's workspace-number overlay on screen. The file holds the
-- chosen layout and the one in use before the first press (the config's own). After a reload
-- or at login the layout is either still the choice (nothing sets it), back to that baseline
-- (the config set it again: lay the choice over it), or something else - a layout picked in
-- Settings -> Hyprland -> Layout, which wins, and the file is dropped.
local LAYOUT_STATE = (os.getenv("XDG_STATE_HOME") or (HOME .. "/.local/state")) .. "/hypr/layout"

local function read_layout_state()
    local f = io.open(LAYOUT_STATE, "r")
    if not f then return nil end
    local chosen, base = f:read("l"), f:read("l")
    f:close()
    if chosen and base and chosen ~= "" then return chosen, base end
end

local function write_layout_state(chosen, base)
    if chosen == base then
        os.remove(LAYOUT_STATE)
        return
    end
    local f = io.open(LAYOUT_STATE, "w")
    if not f then
        os.execute("mkdir -p '" .. LAYOUT_STATE:match("^(.*)/") .. "'")
        f = io.open(LAYOUT_STATE, "w")
        if not f then return end
    end
    f:write(chosen, "\n", base, "\n")
    f:close()
end

function apply_saved_layout()
    local chosen, base = read_layout_state()
    if not chosen then return end
    local current = tostring(hl.get_config("general:layout") or "")
    if current == chosen then return end
    if current == base then
        hl.config({ general = { layout = chosen } })
    else
        os.remove(LAYOUT_STATE)
    end
end

hl.on("hyprland.start", apply_saved_layout)
hl.on("config.reloaded", apply_saved_layout)

-- Step general:layout through `layoutCycle` (variables.lua), wrapping at either end. The switch
-- is made here, so it works with the shell down, and remembered as above; the shell hears it
-- as a custom event (iilayout,<step>,<layout>,<a;b;c>) and shows where in the cycle it landed.
function cycle_layout(step)
    local list = layoutCycle or { "dwindle", "master", "scrolling", "lua:zscroll", "monocle" }
    if #list == 0 then return end
    local current = tostring(hl.get_config("general:layout") or "")
    local index = 0
    for i, name in ipairs(list) do
        if name == current then index = i end
    end
    local target
    if index == 0 then
        target = step > 0 and 1 or #list
    else
        target = (index - 1 + step) % #list + 1
    end
    local name = list[target]
    hl.config({ general = { layout = name } })
    local _, base = read_layout_state()
    write_layout_state(name, base or current)
    hl.dispatch(hl.dsp.event("iilayout," .. step .. "," .. name .. "," .. table.concat(list, ";")))
end

function parse_workspace_map()
    local home_dir = os.getenv("HOME")
    local f = io.open(home_dir .. "/.config/quickshell/config.json", "r")
    if not f then return false, {}, {} end
    local content = f:read("*all")
    f:close()

    local workspacesStart = content:find('"workspaces"%s*:%s*{')
    local useMap = false
    if workspacesStart then
        local matchStart = content:find('"useWorkspaceMap"', workspacesStart)
        if matchStart then
            local val = content:match('"useWorkspaceMap"%s*:%s*(%a+)', matchStart)
            if val == "true" then
                useMap = true
            end
        end
    end

    if not useMap then
        return false, {}, {}
    end

    local map = {}
    local mapStart = content:find('"workspaceMap"', workspacesStart)
    if mapStart then
        local startBr = content:find('{', mapStart)
        local endBr = content:find('}', startBr)
        if startBr and endBr then
            local mapStr = content:sub(startBr + 1, endBr - 1)
            for name, offset in string.gmatch(mapStr, '"([^"]+)"%s*:%s*([0-9]+)') do
                map[name] = tonumber(offset)
            end
        end
    end

    local monitors = hl.get_monitors() or {}
    local sorted_mons = {}
    for _, mon in ipairs(monitors) do
        local offset = map[mon.name] or (mon.id * 6)
        table.insert(sorted_mons, { name = mon.name, offset = offset })
    end
    table.sort(sorted_mons, function(a, b) return a.offset < b.offset end)

    return true, map, sorted_mons
end

function focus_workspace_and_monitor(W)
    local useMap, map, sorted_mons = parse_workspace_map()
    if not useMap then
        hl.dispatch(hl.dsp.focus({ workspace = tostring(W) }))
        return
    end

    -- Parse target workspace ID before any dispatch runs
    local target_ws = nil
    if type(W) == "number" then
        target_ws = W
    elseif type(W) == "string" then
        local active_ws = hl.get_active_workspace()
        local curr = active_ws and active_ws.id or 1
        if W:match("^r%+[0-9]+") or W:match("^%+[0-9]+") then
            local val = tonumber(W:match("[0-9]+"))
            target_ws = curr + val
        elseif W:match("^r%-[0-9]+") or W:match("^%-[0-9]+") then
            local val = tonumber(W:match("[0-9]+"))
            target_ws = curr - val
        else
            target_ws = tonumber(W)
        end
    end

    -- 1. Focus the workspace
    hl.dispatch(hl.dsp.focus({ workspace = tostring(W) }))

    if not target_ws then return end

    local target_mon = nil
    for i, mon in ipairs(sorted_mons) do
        local offset = mon.offset
        local next_offset = sorted_mons[i+1] and sorted_mons[i+1].offset or 99999
        if target_ws >= offset + 1 and target_ws < next_offset + 1 then
            target_mon = mon.name
            break
        end
    end

    if target_mon then
        local active_mon = hl.get_active_monitor()
        if active_mon and active_mon.name ~= target_mon then
            hl.dispatch(hl.dsp.focus({ monitor = target_mon }))
        end
    end
end

-- 3. Apply static workspace-to-monitor rules based on the workspaceMap
local useMap, map, sorted_mons = parse_workspace_map()
if useMap then
    for i, mon in ipairs(sorted_mons) do
        local offset = mon.offset
        local next_offset = sorted_mons[i+1] and sorted_mons[i+1].offset or (offset + 20)
        local limit = next_offset
        if limit > offset + 20 then
            limit = offset + 20
        end
        for ws = offset + 1, limit do
            local ws_name = tostring(ws)
            if hl.workspace_rule then
                hl.workspace_rule({ workspace = ws_name, monitor = mon.name })
            elseif hl.workspace then
                hl.workspace({
                    workspace = ws_name,
                    options = "monitor:" .. mon.name
                })
            else
                hl.config({
                    workspace = ws_name .. ",monitor:" .. mon.name
                })
            end
        end
    end
else
    -- If workspace map is disabled, clear any monitor workspace rules so workspaces can float freely
    for ws = 1, 100 do
        local ws_name = tostring(ws)
        if hl.workspace_rule then
            hl.workspace_rule({ workspace = ws_name, monitor = "" })
        elseif hl.workspace then
            hl.workspace({
                workspace = ws_name,
                options = "monitor:"
            })
        else
            hl.config({
                workspace = ws_name .. ",monitor:"
            })
        end
    end
end
