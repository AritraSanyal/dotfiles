local colors = require("colors")
local displays = require("helpers.displays")

local target_display = displays.get("left", "all")

-- Transparent floating outer bar in vertical left orientation (aejkatappaja pill style)
sbar.bar({
	position = "left",
	display = target_display ~= "none" and target_display or nil,
	hidden = target_display == "none" and "on" or "off",
	topmost = "window",
	height = 40, -- width in vertical mode
	color = colors.transparent,
	padding_right = 0,
	padding_left = 0,
	corner_radius = 9,
	margin = 10, -- top/bottom inset in vertical mode
	sticky = "on",
	y_offset = 10, -- left screen edge gap (bar spans x = 10..50)
	shadow = true,
	blur_radius = 0,
})
