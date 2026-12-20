local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local volume_bg = sbar.add("item", "widgets.volume.bg", {
	position = "right",
	width = 38,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false },
	label = { drawing = false },
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 38,
	},
})

local volume_icon = sbar.add("item", "widgets.volume.icon", {
	position = "right",
	width = 0,
	padding_left = 0,
	padding_right = -17,
	icon = {
		string = icons.volume._100,
		color = colors.grey,
		font = {
			style = settings.font.style_map["Regular"],
			size = 13.0,
		},
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	label = { drawing = false },
	background = { drawing = false },
})

local volume_label = sbar.add("item", "widgets.volume.label", {
	position = "right",
	width = 0,
	padding_left = 0,
	padding_right = -33,
	icon = { drawing = false },
	label = {
		string = "--%",
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 9.0,
		},
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	background = { drawing = false },
})

sbar.add("item", "widgets.volume.gap", {
	position = "right",
	width = 6,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false },
	label = { drawing = false },
	background = { drawing = false },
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
	volume_icon:set({ icon = { string = icon } })
	volume_label:set({ label = { string = lead .. vol .. "%" } })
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

local function scroll_volume(env)
	local delta = env.SCROLL_DELTA
	sbar.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end

for _, item in ipairs({ volume_bg, volume_icon, volume_label }) do
	item:subscribe("mouse.clicked", open_sound)
	item:subscribe("mouse.scrolled", scroll_volume)
end
