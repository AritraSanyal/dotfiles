local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")
local pill = require("helpers.pill")

-- ============================================================================
-- 1. STYLE CONFIG
--   "numbers" -> compact centered dimmed numbers (no box, clickable)
--   "dots"    -> compact centered subtle dots • (no box, clickable)
--   "hide"    -> hide empty unfocused workspaces completely
-- ============================================================================
local EMPTY_STYLE = "hide"

-- ============================================================================
-- 2. EVENTS & WORKSPACE DISCOVERY
-- ============================================================================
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

-- ============================================================================
-- 3. ITEM REFERENCES & SHARED COLORS
-- ============================================================================
local spaces = {}
local space_apps = {}
local space_bgs = {}
local space_gaps = {}

local empty_icon_color = colors.with_alpha(colors.grey, 0.55)

-- ============================================================================
-- 4. INITIALIZE WORKSPACE ITEMS
-- ============================================================================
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
			width = 40,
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
			width = 40,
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

	pill.subscribe_all({ bg, space, app }, "mouse.clicked", function()
		sbar.exec("aerospace workspace " .. sid)
	end)
end

-- ============================================================================
-- 5. WORKSPACE STATE & LAYOUT UPDATER
-- ============================================================================
-- Cache focused workspace and per-workspace render keys to skip unchanged IPC updates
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
				local bg = space_bgs[sid]
				local space = spaces[sid]
				local app = space_apps[sid]
				local gap = space_gaps[sid]
				local selected = sid == active
				local apps = apps_by_ws[sid] or {}
				local occupied = #apps > 0
				local collapsed = (not selected) and not occupied

				if collapsed then
					local state_key = "collapsed"
					if prev_state[sid] == state_key then
						goto continue
					end
					prev_state[sid] = state_key

					-- STATE A: Empty & unfocused (no trailing gap so top/bottom spacing stays even)
					bg:set({ drawing = false })
					app:set({ drawing = false })
					gap:set({ drawing = false })

					if EMPTY_STYLE == "hide" then
						space:set({ drawing = false })
					else
						local is_dots = EMPTY_STYLE == "dots"
						space:set({
							drawing = true,
							width = is_dots and 14 or 18,
							padding_left = 0,
							padding_right = 0,
							icon = {
								string = is_dots and "•" or sid,
								font = {
									family = settings.font.text,
									style = settings.font.style_map["Bold"],
									size = is_dots and 13.0 or 11.0,
								},
								highlight = false,
								color = empty_icon_color,
								width = 40,
								padding_left = 0,
								padding_right = 0,
								align = "center",
							},
							background = { drawing = false },
						})
					end
				elseif occupied then
					-- STATE B: Occupied (workspace number + up to 2 centered app icons)
					local g1 = app_icons[apps[1]] or app_icons["default"]
					local g2 = apps[2] and (app_icons[apps[2]] or app_icons["default"]) or nil
					local icon_str = g2 and (g1 .. " " .. g2) or g1
					local state_key = "occupied:" .. tostring(selected) .. ":" .. icon_str
					if prev_state[sid] == state_key then
						goto continue
					end
					prev_state[sid] = state_key

					local app_font_size = g2 and 10.0 or 12.0

					bg:set({
						drawing = true,
						width = 40,
						padding_left = 0,
						padding_right = 0,
						background = {
							drawing = true,
							border_color = selected and colors.highlight or colors.bg2,
						},
					})
					space:set({
						drawing = true,
						width = 0,
						padding_left = -33,
						padding_right = 0,
						icon = {
							string = sid,
							font = {
								family = settings.font.text,
								style = settings.font.style_map["Heavy"],
								size = 12.0,
							},
							highlight = selected,
							color = colors.white,
							width = 40,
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
							width = 40,
							padding_left = 0,
							padding_right = 0,
							align = "center",
						},
					})
					gap:set({ drawing = true, width = 6 })
				else
					local state_key = "focused_empty"
					if prev_state[sid] == state_key then
						goto continue
					end
					prev_state[sid] = state_key

					-- STATE C: Focused & empty (full 40x40 highlighted pill)
					bg:set({ drawing = false })
					app:set({ drawing = false })
					space:set({
						drawing = true,
						width = 40,
						padding_left = 0,
						padding_right = 0,
						icon = {
							string = sid,
							font = {
								family = settings.font.text,
								style = settings.font.style_map["Heavy"],
								size = 14.0,
							},
							highlight = true,
							color = colors.white,
							width = 40,
							padding_left = 0,
							padding_right = 0,
							align = "center",
						},
						background = {
							drawing = true,
							border_color = colors.highlight,
						},
					})
					gap:set({ drawing = true, width = 6 })
				end
				::continue::
			end
		end)
	end

	if focused and focused ~= "" then
		apply(focused)
	else
		sbar.exec("aerospace list-workspaces --focused 2>/dev/null", apply)
	end
end

-- ============================================================================
-- 6. EVENT SUBSCRIPTIONS & INITIAL RENDER
-- ============================================================================
local space_observer = sbar.add("item", "space_observer", {
	drawing = false,
	updates = true,
})

-- Reuse cached focus on app switches; clear state cache on forced reload/wake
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
