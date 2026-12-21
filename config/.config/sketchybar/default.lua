local settings = require("settings")
local colors = require("colors")

-- Equivalent to the --default domain (tuned for 40px vertical left bar)
sbar.default({
	updates = "when_shown",
	icon = {
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		color = colors.white,
		padding_left = 0,
		padding_right = 0,
		background = { image = { corner_radius = 9 } },
	},
	label = {
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Bold"],
			size = 11.0,
		},
		color = colors.sora.primary,
		padding_left = 0,
		padding_right = 0,
	},
	background = {
		height = 24,
		color = colors.bar.bg,
		corner_radius = 9,
		border_width = 2,
		border_color = colors.bg2,
		image = {
			corner_radius = 9,
			border_color = colors.grey,
			border_width = 1,
		},
	},
	popup = {
		background = {
			border_width = 2,
			corner_radius = 9,
			border_color = colors.popup.border,
			color = colors.popup.bg,
			shadow = { drawing = true },
		},
		blur_radius = 50,
	},
	padding_left = 2,
	padding_right = 2,
	scroll_texts = true,
	sticky = "on",
})
