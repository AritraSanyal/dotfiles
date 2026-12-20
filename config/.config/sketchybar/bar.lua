local colors = require("colors")

-- Transparent floating outer bar matching aejkatappaja/dotfiles
sbar.bar({
	position = "top",
	topmost = "window",
	height = 40,
	color = colors.transparent,
	padding_right = 0,
	padding_left = 0,
	corner_radius = 9,
	-- Bar margin (5) + item padding_left (5) = 10, flush with AeroSpace outer.left/right (10)
	margin = 5,
	sticky = "on",
	y_offset = 10,
	shadow = true,
	blur_radius = 0,
})
