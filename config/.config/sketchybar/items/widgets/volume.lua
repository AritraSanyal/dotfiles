local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local volume = sbar.add("item", "widgets.volume", {
	position = "right",
	icon = {
		string = icons.volume._100,
		color = colors.grey,
		padding_left = 8,
		font = {
			style = settings.font.style_map["Regular"],
			size = 14.0,
		},
	},
	label = {
		string = "--%",
		color = colors.white,
		padding_right = 8,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
	},
	padding_left = 1,
	padding_right = 1,
	background = {
		color = colors.bar.bg,
		border_width = 2,
	},
})

-- Double border matching clock & calendar pills
sbar.add("bracket", "widgets.volume.bracket", { volume.name }, {
	background = {
		color = colors.transparent,
		height = 26,
		border_color = colors.bg2,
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
