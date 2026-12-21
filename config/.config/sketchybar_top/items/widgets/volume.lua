local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local volume = sbar.add("item", "widgets.volume", {
	position = "right",
	icon = {
		string = icons.volume._100,
		color = colors.grey,
		font = { style = settings.font.style_map["Regular"], size = 14.0 },
		padding_left = 10,
		padding_right = 4,
	},
	label = {
		string = "--%",
		color = colors.white,
		font = { family = settings.font.numbers, style = settings.font.style_map["Bold"], size = 11.0 },
		padding_left = 0,
		padding_right = 10,
	},
	padding_left = 3,
	padding_right = 3,
	background = {
		drawing = true,
		height = 32,
	},
})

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

	volume:set({
		icon = { string = icon },
		label = { string = current_volume .. "%" },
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
end)
