local colors = require("colors")
local icons = require("icons")

sbar.add("item", "apple", {
	icon = {
		font = { size = 16.0 },
		string = icons.apple,
		padding_left = 10,
		padding_right = 10,
		color = colors.sora.primary,
	},
	label = { drawing = false },
	padding_left = 0,
	padding_right = 6,
	background = {
		drawing = true,
		height = 32,
	},
	click_script = "open -a 'System Information'",
})
