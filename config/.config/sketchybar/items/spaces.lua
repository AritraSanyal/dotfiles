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
local space_bgs = {}
local space_gaps = {}

local chip_bg = colors.with_alpha(colors.black, 0.92)
local chip_icon_color = colors.with_alpha(colors.grey, 0.55)

-- Verified position=left stacking formula (no brackets, no negative icon.padding_right):
-- bg  (width=40, bg.height=40, pad=0) -> spans [Y, Y+40], cursor advances to Y+40.
-- icon (width=0, pad_l=-33)           -> Y + 7  (7px inside top edge).
-- app  (width=0, pad_l=-20)           -> Y + 20 (ends Y+32, 8px inside bottom edge).
-- gap  (width=6, hidden when collapsed) -> next pill starts at Y + 46.
for _, sid in ipairs(workspace_ids) do
	local bg = sbar.add("item", "space." .. sid .. ".bg", {
		width = 40,
		icon = { drawing = false },
		label = { drawing = false },
		padding_left = 0,
		padding_right = 0,
		background = {
			drawing = true,
			color = colors.bar.bg,
			border_width = 2,
			height = 40,
			corner_radius = 9,
			border_color = colors.bg2,
		},
	})

	local space = sbar.add("item", "space." .. sid, {
		width = 0,
		padding_left = -33,
		padding_right = 0,
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 12.0 },
			string = sid,
			padding_left = 0,
			padding_right = 0,
			color = colors.white,
			highlight_color = colors.orange,
			align = "center",
		},
		label = { drawing = false },
		background = { drawing = false },
	})

	local app = sbar.add("item", "space." .. sid .. ".app", {
		drawing = false,
		width = 0,
		padding_left = -20,
		padding_right = 0,
		icon = { drawing = false },
		label = {
			font = "sketchybar-app-font:Regular:12.0",
			color = colors.white,
			highlight_color = colors.sora.primary,
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		background = { drawing = false },
	})

	local gap = sbar.add("item", "space." .. sid .. ".gap", {
		width = 6,
		icon = { drawing = false },
		label = { drawing = false },
		padding_left = 0,
		padding_right = 0,
		background = { drawing = false },
	})

	space_bgs[sid] = bg
	spaces[sid] = space
	space_apps[sid] = app
	space_gaps[sid] = gap

	for _, item in ipairs({ bg, space, app }) do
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
					local bg = space_bgs[sid]
					local space = spaces[sid]
					local app = space_apps[sid]
					local gap = space_gaps[sid]
					local selected = sid == active
					local apps = apps_by_ws[sid] or {}
					local occupied = #apps > 0
					local collapsed = (not selected) and (not occupied)

					if collapsed then
						-- Dimmed compact chip deck (17px step with h=20 -> clean 3px overlap, no hover fan-out)
						bg:set({ drawing = false })
						app:set({ drawing = false })
						gap:set({ drawing = false })
						space:set({
							width = 17,
							padding_left = 0,
							padding_right = 0,
							icon = {
								font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 10.0 },
								highlight = false,
								color = chip_icon_color,
								padding_left = 0,
								padding_right = 0,
								align = "center",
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
					elseif occupied then
						local g1 = app_icons[apps[1]] or app_icons["default"]
						local g2 = apps[2] and (app_icons[apps[2]] or app_icons["default"]) or nil
						local icon_str = g2 and (g1 .. " " .. g2) or g1
						local app_font_size = g2 and 10.0 or 12.0

						bg:set({
							drawing = true,
							width = 40,
							padding_left = 0,
							padding_right = 0,
							background = {
								drawing = true,
								color = colors.bar.bg,
								border_width = 2,
								height = 40,
								corner_radius = 9,
								border_color = selected and colors.highlight or colors.bg2,
							},
						})
						space:set({
							width = 0,
							padding_left = -33,
							padding_right = 0,
							icon = {
								font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 12.0 },
								highlight = selected,
								color = colors.white,
								padding_left = 0,
								padding_right = 0,
								align = "center",
							},
							background = { drawing = false },
						})
						app:set({
							drawing = true,
							width = 0,
							padding_left = -20,
							padding_right = 0,
							label = {
								string = icon_str,
								font = "sketchybar-app-font:Regular:" .. app_font_size,
								highlight = selected,
								padding_left = 0,
								padding_right = 0,
								align = "center",
							},
						})
						gap:set({ drawing = true, width = 6 })
					else
						-- Focused & empty: single centered highlighted pill
						bg:set({ drawing = false })
						app:set({ drawing = false })
						gap:set({ drawing = true, width = 6 })
						space:set({
							width = 30,
							padding_left = 0,
							padding_right = 0,
							icon = {
								font = { family = settings.font.text, style = settings.font.style_map["Heavy"], size = 13.0 },
								highlight = true,
								color = colors.white,
								padding_left = 0,
								padding_right = 0,
								align = "center",
							},
							background = {
								drawing = true,
								color = colors.bar.bg,
								border_width = 2,
								height = 30,
								corner_radius = 9,
								border_color = colors.highlight,
							},
						})
					end
				end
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
