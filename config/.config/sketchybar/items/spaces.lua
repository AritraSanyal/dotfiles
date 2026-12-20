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
local space_brackets = {}
local space_paddings = {}

local chip_bg = colors.with_alpha(colors.black, 0.92)
local chip_icon_color = colors.with_alpha(colors.grey, 0.55)

for _, sid in ipairs(workspace_ids) do
	local space = sbar.add("item", "space." .. sid, {
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 14.0 },
			string = sid,
			padding_left = 15,
			padding_right = 8,
			color = colors.white,
			highlight_color = colors.orange,
		},
		label = {
			string = "",
			drawing = false,
			padding_right = 20,
			color = colors.white,
			highlight_color = colors.sora.primary,
			font = "sketchybar-app-font:Regular:16.0",
			y_offset = -1,
		},
		padding_right = 1,
		padding_left = 1,
		background = {
			color = colors.bar.bg,
			border_width = 2,
			height = 28,
			corner_radius = 9,
			border_color = colors.black,
		},
	})

	spaces[sid] = space

	-- Single item bracket for double-border pill matching aejkatappaja/dotfiles
	space_brackets[sid] = sbar.add("bracket", { space.name }, {
		background = {
			color = colors.transparent,
			border_color = colors.bg2,
			height = 30,
			border_width = 2,
		},
	})

	-- Padding between full workspace pills (hidden when collapsed into stacked deck)
	space_paddings[sid] = sbar.add("item", "space.padding." .. sid, {
		width = settings.group_paddings,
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
							-- Overlapped dimmed stacked chip (no hover fan-out)
							space:set({
								padding_left = prev_collapsed and -5 or 2,
								padding_right = 1,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 11.0 },
									highlight = false,
									color = chip_icon_color,
									padding_left = 6,
									padding_right = 6,
								},
								label = {
									string = "",
									drawing = false,
								},
								background = {
									color = chip_bg,
									border_width = 1,
									height = 22,
									corner_radius = 6,
									border_color = colors.bg2,
								},
							})
							space_brackets[sid]:set({
								background = { drawing = false },
							})
							space_paddings[sid]:set({ drawing = false })
						else
							local icon_line = ""
							for _, app in ipairs(apps) do
								local lookup = app_icons[app]
								local glyph = lookup == nil and app_icons["default"] or lookup
								icon_line = icon_line .. " " .. glyph
							end

							space:set({
								padding_left = 1,
								padding_right = 1,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 14.0 },
									highlight = selected,
									color = colors.white,
									padding_left = 15,
									padding_right = occupied and 8 or 15,
								},
								label = {
									string = icon_line,
									drawing = occupied,
									highlight = selected,
									padding_right = 20,
								},
								background = {
									color = colors.bar.bg,
									border_width = 2,
									height = 28,
									corner_radius = 9,
									border_color = selected and colors.highlight or colors.bar.bg,
								},
							})
							space_brackets[sid]:set({
								background = {
									drawing = true,
									border_color = selected and colors.grey or colors.bg2,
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
