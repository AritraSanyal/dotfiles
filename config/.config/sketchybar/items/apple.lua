local colors = require("colors")
local icons = require("icons")

-- Top spacing
sbar.add("item", { width = 6, background = { drawing = false } })

sbar.add("item", "apple", {
	width = 36,
	icon = {
		font = { size = 18.0 },
		string = icons.apple,
		padding_left = 10,
		padding_right = 10,
		color = colors.sora.primary,
		align = "center",
	},
	label = { drawing = false },
	padding_left = 0,
	padding_right = 0,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 36,
	},
	click_script = "open -a 'System Information'",
})

-- Spacing below apple pill
sbar.add("item", { width = 8, background = { drawing = false } })
