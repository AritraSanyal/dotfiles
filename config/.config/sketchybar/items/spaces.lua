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

for _, sid in ipairs(workspace_ids) do
	local space = sbar.add("item", "space." .. sid, {
		icon = {
			font = { family = settings.font.text, style = settings.font.style_map["Heavy"] },
			string = sid,
			padding_left = 15,
			padding_right = 8,
			color = colors.white,
			highlight_color = colors.orange,
		},
		label = {
			string = " —",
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

	-- Padding between workspace pills
	sbar.add("item", "space.padding." .. sid, {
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
					for sid, space in pairs(spaces) do
						local selected = sid == active
						local apps = apps_by_ws[sid] or {}
						local icon_line = ""
						for _, app in ipairs(apps) do
							local lookup = app_icons[app]
							local glyph = lookup == nil and app_icons["default"] or lookup
							icon_line = icon_line .. " " .. glyph
						end
						if icon_line == "" then
							icon_line = " —"
						end

						space:set({
							icon = { highlight = selected },
							label = { string = icon_line, highlight = selected },
							background = { border_color = selected and colors.highlight or colors.bar.bg },
						})
						space_brackets[sid]:set({
							background = { border_color = selected and colors.grey or colors.bg2 },
						})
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
