local colors = require("colors")
local icons = require("icons")

-- Padding item required because of bracket
sbar.add("item", { width = 5 })

local apple = sbar.add("item", "apple", {
	icon = {
		font = { size = 19.0 },
		string = icons.apple,
		padding_right = 14,
		padding_left = 8,
		color = colors.sora.primary,
	},
	label = { drawing = false },
	padding_left = 1,
	padding_right = 1,
	click_script = "open -a 'System Information'",
})

-- Match upstream bracket spacing
sbar.add("bracket", { apple.name }, {
	background = {
		height = 30,
	},
})

-- Padding item required because of bracket
sbar.add("item", { width = 7 })
