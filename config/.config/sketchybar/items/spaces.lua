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
local space_paddings = {}

local chip_bg = colors.with_alpha(colors.black, 0.92)
local chip_icon_color = colors.with_alpha(colors.grey, 0.55)

-- Single-item pills (no brackets: SketchyBar v2.24.1 breaks brackets in position=left)
for _, sid in ipairs(workspace_ids) do
	local space = sbar.add("item", "space." .. sid, {
		width = 32,
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 12.0 },
			string = sid,
			width = 32,
			padding_left = 0,
			padding_right = -32,
			y_offset = 8,
			color = colors.white,
			highlight_color = colors.orange,
			align = "center",
		},
		label = {
			drawing = false,
			font = "sketchybar-app-font:Regular:12.0",
			width = 32,
			padding_left = 0,
			padding_right = 0,
			y_offset = -8,
			color = colors.white,
			highlight_color = colors.sora.primary,
			align = "center",
		},
		padding_left = 3,
		padding_right = 3,
		background = {
			drawing = true,
			color = colors.bar.bg,
			border_width = 2,
			height = 42,
			corner_radius = 9,
			border_color = colors.bg2,
		},
	})

	spaces[sid] = space

	-- Spacing between full pills (hidden when collapsed into stacked deck)
	space_paddings[sid] = sbar.add("item", "space.padding." .. sid, {
		width = 4,
	})

	space:subscribe("mouse.clicked", function()
		sbar.exec("aerospace workspace " .. sid)
	end)
end

local function update_all_spaces(focused)
	local function apply(active)
		active = (active or ""):gsub("%s+", "")
		sbar.exec(
			"aerospace list-windows --all --format '%{workspace}|%{app-name}' 2>/dev/null",
			function(result)
				local apps_by_ws = {}
				local seen_by_ws = {}
				for line in (result or ""):gmatch("[^\r\n]+") do
					local ws, app = line:match("^([^|]+)|(.+)$")
					if ws and app then
						apps_by_ws[ws] = apps_by_ws[ws] or {}
						seen_by_ws[ws] = seen_by_ws[ws] or {}
						if not seen_by_ws[ws][app] then
							seen_by_ws[ws][app] = true
							apps_by_ws[ws][#apps_by_ws[ws] + 1] = app
						end
					end
				end

				sbar.animate("tanh", 10, function()
					local prev_collapsed = false
					for _, sid in ipairs(workspace_ids) do
						local space = spaces[sid]
						local selected = sid == active
						local apps = apps_by_ws[sid] or {}
						local occupied = #apps > 0
						local collapsed = (not selected) and (not occupied)

						if collapsed then
							-- Fixed-width overlapped dimmed deck (no hover fan-out)
							space:set({
								width = 26,
								padding_left = prev_collapsed and -4 or 3,
								padding_right = 0,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 10.0 },
									width = 26,
									padding_left = 0,
									padding_right = 0,
									y_offset = 0,
									highlight = false,
									color = chip_icon_color,
									align = "center",
								},
								label = {
									drawing = false,
								},
								background = {
									drawing = true,
									color = chip_bg,
									border_width = 1,
									height = 20,
									corner_radius = 6,
									border_color = colors.bg2,
								},
							})
							space_paddings[sid]:set({ drawing = false })
						elseif occupied then
							-- Up to 2 app icons side-by-side inside the 32px pill below the space number
							local g1 = app_icons[apps[1]] or app_icons["default"]
							local g2 = apps[2] and (app_icons[apps[2]] or app_icons["default"]) or nil
							local icon_str = g2 and (g1 .. " " .. g2) or g1
							local app_font_size = g2 and 10.0 or 13.0

							space:set({
								width = 32,
								padding_left = 3,
								padding_right = 3,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 12.0 },
									width = 32,
									padding_left = 0,
									padding_right = -32,
									y_offset = 8,
									highlight = selected,
									color = colors.white,
									align = "center",
								},
								label = {
									drawing = true,
									string = icon_str,
									font = "sketchybar-app-font:Regular:" .. app_font_size,
									width = 32,
									padding_left = 0,
									padding_right = 0,
									y_offset = -8,
									highlight = selected,
									align = "center",
								},
								background = {
									drawing = true,
									color = colors.bar.bg,
									border_width = 2,
									height = 42,
									corner_radius = 9,
									border_color = selected and colors.highlight or colors.bg2,
								},
							})
							space_paddings[sid]:set({ drawing = true })
						else
							-- Focused & empty: compact highlighted pill
							space:set({
								width = 32,
								padding_left = 3,
								padding_right = 3,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 13.0 },
									width = 32,
									padding_left = 0,
									padding_right = 0,
									y_offset = 0,
									highlight = true,
									color = colors.white,
									align = "center",
								},
								label = {
									drawing = false,
								},
								background = {
									drawing = true,
									color = colors.bar.bg,
									border_width = 2,
									height = 28,
									corner_radius = 9,
									border_color = colors.highlight,
								},
							})
							space_paddings[sid]:set({ drawing = true })
						end

						prev_collapsed = collapsed
					end
				end)
			end
		)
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

space_observer:subscribe({ "front_app_switched", "forced", "system_woke" }, function()
	update_all_spaces(nil)
end)

update_all_spaces(nil)
