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
local space_apps = {}
local space_brackets = {}
local space_paddings = {}

local chip_bg = colors.with_alpha(colors.black, 0.92)
local chip_icon_color = colors.with_alpha(colors.grey, 0.55)

for _, sid in ipairs(workspace_ids) do
	local space = sbar.add("item", "space." .. sid, {
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 13.0 },
			string = sid,
			padding_left = 4,
			padding_right = 4,
			color = colors.white,
			highlight_color = colors.orange,
			align = "center",
		},
		label = { drawing = false },
		padding_left = 3,
		padding_right = 3,
		background = {
			color = colors.transparent,
			border_width = 0,
			height = 20,
			corner_radius = 6,
		},
	})

	local app1 = sbar.add("item", "space." .. sid .. ".app1", {
		drawing = false,
		icon = { drawing = false },
		label = {
			font = "sketchybar-app-font:Regular:14.0",
			color = colors.white,
			highlight_color = colors.sora.primary,
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		padding_left = 1,
		padding_right = 2,
		background = { drawing = false },
	})

	local app2 = sbar.add("item", "space." .. sid .. ".app2", {
		drawing = false,
		icon = { drawing = false },
		label = {
			font = "sketchybar-app-font:Regular:14.0",
			color = colors.white,
			highlight_color = colors.sora.primary,
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		padding_left = 1,
		padding_right = 3,
		background = { drawing = false },
	})

	spaces[sid] = space
	space_apps[sid] = { app1, app2 }

	-- Single floating pill bracket wrapping space number + up to 2 stacked app icons
	space_brackets[sid] = sbar.add("bracket", "space.bracket." .. sid, {
		space.name,
		app1.name,
		app2.name,
	}, {
		background = {
			color = colors.bar.bg,
			border_color = colors.bg2,
			border_width = 2,
			corner_radius = 9,
		},
	})

	-- Spacing between full pills (hidden when collapsed into stacked deck)
	space_paddings[sid] = sbar.add("item", "space.padding." .. sid, {
		width = 5,
	})

	for _, item in ipairs({ space, app1, app2 }) do
		item:subscribe("mouse.clicked", function()
			sbar.exec("aerospace workspace " .. sid)
		end)
	end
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
						local app1, app2 = space_apps[sid][1], space_apps[sid][2]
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
									font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 10.0 },
									highlight = false,
									color = chip_icon_color,
									padding_left = 4,
									padding_right = 4,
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
							app1:set({ drawing = false })
							app2:set({ drawing = false })
							space_brackets[sid]:set({
								background = { drawing = false },
							})
							space_paddings[sid]:set({ drawing = false })
						else
							local g1 = apps[1] and (app_icons[apps[1]] or app_icons["default"]) or nil
							local g2 = apps[2] and (app_icons[apps[2]] or app_icons["default"]) or nil

							space:set({
								padding_left = 3,
								padding_right = occupied and 2 or 3,
								icon = {
									font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 13.0 },
									highlight = selected,
									color = colors.white,
									padding_left = 4,
									padding_right = 4,
								},
								background = { drawing = false },
							})

							if g1 then
								app1:set({
									drawing = true,
									label = { string = g1, highlight = selected },
									padding_right = g2 and 2 or 4,
								})
							else
								app1:set({ drawing = false })
							end

							if g2 then
								app2:set({
									drawing = true,
									label = { string = g2, highlight = selected },
									padding_right = 4,
								})
							else
								app2:set({ drawing = false })
							end

							space_brackets[sid]:set({
								background = {
									drawing = true,
									color = colors.bar.bg,
									border_width = 2,
									corner_radius = 9,
									border_color = selected and colors.highlight or colors.bg2,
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
