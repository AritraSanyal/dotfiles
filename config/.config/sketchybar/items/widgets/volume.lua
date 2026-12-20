local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

-- Single-item pill (no bracket: SketchyBar v2.24.1 breaks brackets in position=left)
local volume = sbar.add("item", "widgets.volume", {
	position = "right",
	width = 32,
	icon = {
		string = icons.volume._100,
		color = colors.grey,
		font = {
			style = settings.font.style_map["Regular"],
			size = 13.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = -32,
		y_offset = 8,
	},
	label = {
		string = "--%",
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 9.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = 0,
		y_offset = -8,
	},
	padding_left = 3,
	padding_right = 3,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 38,
	},
})

sbar.add("item", "widgets.volume.padding", {
	position = "right",
	width = settings.group_paddings,
})

local function apply_volume(raw)
	local vol = tonumber(raw)
	if not vol then
		return
	end
	local icon = icons.volume._0
	if vol > 60 then
		icon = icons.volume._100
	elseif vol > 30 then
		icon = icons.volume._66
	elseif vol > 10 then
		icon = icons.volume._33
	elseif vol > 0 then
		icon = icons.volume._10
	end
	local lead = vol < 10 and "0" or ""
	volume:set({
		icon = { string = icon },
		label = { string = lead .. vol .. "%" },
	})
end

volume:subscribe("volume_change", function(env)
	apply_volume(env.INFO)
end)

volume:subscribe({ "forced", "system_woke" }, function()
	sbar.exec("osascript -e 'output volume of (get volume settings)'", apply_volume)
end)

volume:subscribe("mouse.clicked", function()
	sbar.exec("open 'x-apple.systempreferences:com.apple.preference.sound'")
end)

volume:subscribe("mouse.scrolled", function(env)
	local delta = env.SCROLL_DELTA
	sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end)
