local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

sbar.add("event", "aerospace_workspace_change")

local function list_lines(cmd)
	local handle = io.popen(cmd)
	if not handle then
		return {}
	end
	local out = handle:read("*a") or ""
	handle:close()
	local lines = {}
	for line in out:gmatch("[^\r\n]+") do
		lines[#lines + 1] = line
	end
	return lines
end

local workspace_ids = list_lines("aerospace list-workspaces --all 2>/dev/null")
if #workspace_ids == 0 then
	workspace_ids = { "1", "2", "3", "4", "5", "6", "7", "8", "9" }
end

local spaces = {}
for _, sid in ipairs(workspace_ids) do
	local space = sbar.add("item", "space." .. sid, {
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 12.0 },
			string = sid,
			padding_left = 10,
			padding_right = 4,
			color = colors.white,
			highlight_color = colors.orange,
		},
		label = {
			font = "sketchybar-app-font:Regular:12.0",
			color = colors.white,
			highlight_color = colors.sora.primary,
			padding_left = 2,
			padding_right = 10,
		},
		padding_left = 3,
		padding_right = 3,
		background = {
			drawing = true,
			height = 32,
		},
	})

	space:subscribe("mouse.clicked", function()
		sbar.exec("aerospace workspace " .. sid)
	end)

	spaces[sid] = space
end

local last_focused = nil
local prev_state = {}

local function update_all_spaces(focused)
	local function apply(active)
		active = (active or ""):gsub("%s+", "")
		if active ~= "" then
			last_focused = active
		end

		sbar.exec("aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null", function(result)
			local apps_by_ws = {}
			local seen_by_ws = {}
			for line in (result or ""):gmatch("[^\r\n]+") do
				local ws, app_name = line:match("^([^|]+)|(.+)$")
				if ws and app_name then
					apps_by_ws[ws] = apps_by_ws[ws] or {}
					seen_by_ws[ws] = seen_by_ws[ws] or {}
					if not seen_by_ws[ws][app_name] then
						seen_by_ws[ws][app_name] = true
						apps_by_ws[ws][#apps_by_ws[ws] + 1] = app_name
					end
				end
			end

			for _, sid in ipairs(workspace_ids) do
				local space = spaces[sid]
				local selected = sid == active
				local apps = apps_by_ws[sid] or {}
				local occupied = #apps > 0
				local collapsed = (not selected) and not occupied

				if collapsed then
					if prev_state[sid] ~= "collapsed" then
						prev_state[sid] = "collapsed"
						space:set({ drawing = false })
					end
				elseif occupied then
					local g1 = app_icons[apps[1]] or app_icons["default"]
					local g2 = apps[2] and (app_icons[apps[2]] or app_icons["default"]) or nil
					local icon_str = g2 and (g1 .. " " .. g2) or g1
					local state_key = "occupied:" .. tostring(selected) .. ":" .. icon_str
					if prev_state[sid] ~= state_key then
						prev_state[sid] = state_key
						space:set({
							drawing = true,
							icon = { highlight = selected, padding_right = 4 },
							label = { drawing = true, string = icon_str, highlight = selected },
							background = { border_color = selected and colors.highlight or colors.bg2 },
						})
					end
				else
					if prev_state[sid] ~= "focused_empty" then
						prev_state[sid] = "focused_empty"
						space:set({
							drawing = true,
							icon = { highlight = true, padding_right = 10 },
							label = { drawing = false },
							background = { border_color = colors.highlight },
						})
					end
				end
			end
		end)
	end

	if focused and focused ~= "" then
		apply(focused)
	else
		sbar.exec("aerospace list-workspaces --focused 2>/dev/null", apply)
	end
end

local space_observer = sbar.add("item", "space_observer", {
	drawing = false,
	updates = true,
})

space_observer:subscribe("aerospace_workspace_change", function(env)
	update_all_spaces(env.FOCUSED_WORKSPACE)
end)

space_observer:subscribe("front_app_switched", function()
	update_all_spaces(last_focused)
end)

space_observer:subscribe({ "forced", "system_woke" }, function()
	prev_state = {}
	update_all_spaces(nil)
end)
