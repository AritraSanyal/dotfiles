local colors = require("colors")
local displays = require("helpers.displays")

local env_display = os.getenv("SKETCHYBAR_TOP_DISPLAY")
local target_display = (env_display and env_display ~= "") and env_display or displays.get("top", "all")

-- Transparent floating top bar for portrait external displays
sbar.bar({
	position = "top",
	display = target_display ~= "none" and target_display or nil,
	hidden = target_display == "none" and "on" or "off",
	topmost = "window",
	height = 38,
	color = colors.transparent,
	padding_left = 8,
	padding_right = 8,
	corner_radius = 9,
	margin = 8,
	y_offset = 6,
	sticky = "on",
	shadow = true,
	blur_radius = 0,
})
