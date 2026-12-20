local colors = require("colors")
local icons = require("icons")

-- Top spacing
sbar.add("item", { width = 4 })

sbar.add("item", "apple", {
	width = 32,
	icon = {
		font = { size = 17.0 },
		string = icons.apple,
		width = 32,
		padding_left = 0,
		padding_right = 0,
		color = colors.sora.primary,
		align = "center",
	},
	label = { drawing = false },
	padding_left = 4,
	padding_right = 4,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 30,
	},
	click_script = "open -a 'System Information'",
})

-- Spacing below apple pill
sbar.add("item", { width = 6 })
