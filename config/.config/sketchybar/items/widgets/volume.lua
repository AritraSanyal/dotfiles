local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local pill = require("helpers.pill")

-- Volume pill: updates via system volume_change events and supports scroll wheel control
local volume_bg, volume_icon, volume_label = pill.add_bottom_pill({
	name = "widgets.volume",
	icon_str = icons.volume._100,
	icon_color = colors.grey,
	icon_font_style = settings.font.style_map["Regular"],
	icon_size = 13.0,
	icon_pad_r = -17,
	label_str = "--%",
	label_color = colors.white,
	label_font_family = settings.font.numbers,
	label_size = 9.0,
	label_pad_r = -33,
})

-- Cached in Lua so scroll events can compute target volume without querying osascript
local current_volume = 0

local function apply_volume(raw)
	local vol = tonumber(raw)
	if not vol then
		return
	end
	current_volume = math.max(0, math.min(100, math.floor(vol + 0.5)))

	local icon = icons.volume._0
	if current_volume > 60 then
		icon = icons.volume._100
	elseif current_volume > 30 then
		icon = icons.volume._66
	elseif current_volume > 10 then
		icon = icons.volume._33
	elseif current_volume > 0 then
		icon = icons.volume._10
	end
	local lead = current_volume < 10 and "0" or ""
	volume_icon:set({ icon = { string = icon } })
	volume_label:set({ label = { string = lead .. current_volume .. "%" } })
end

volume_bg:subscribe("volume_change", function(env)
	apply_volume(env.INFO)
end)

volume_bg:subscribe({ "forced", "system_woke" }, function()
	sbar.exec("osascript -e 'output volume of (get volume settings)'", apply_volume)
end)

local function open_sound()
	sbar.exec("open 'x-apple.systempreferences:com.apple.preference.sound'")
end

-- Clamp locally and apply immediately to avoid spawning nested osascript queries per tick
local function scroll_volume(env)
	local delta = tonumber(env.SCROLL_DELTA) or 0
	if delta == 0 then
		return
	end
	local target = math.max(0, math.min(100, current_volume + delta))
	if target == current_volume then
		return
	end
	apply_volume(target)
	sbar.exec("osascript -e 'set volume output volume " .. target .. "'")
end

pill.subscribe_all({ volume_bg, volume_icon, volume_label }, "mouse.clicked", open_sound)
pill.subscribe_all({ volume_bg, volume_icon, volume_label }, "mouse.scrolled", scroll_volume)
