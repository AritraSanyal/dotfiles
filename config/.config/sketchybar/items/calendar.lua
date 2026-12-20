local settings = require("settings")
local colors = require("colors")

-- Bottom spacing
sbar.add("item", { position = "right", width = 4 })

-- Clock pill (bottommost): single-item stacked HH over MM
local clock = sbar.add("item", "clock", {
	position = "right",
	update_freq = 30,
	width = 32,
	icon = {
		string = os.date("%H"),
		color = colors.sora.primary,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = -32,
		y_offset = 8,
	},
	label = {
		string = os.date("%M"),
		color = colors.sora.primary,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = 0,
		y_offset = -8,
	},
	padding_left = 3,
	padding_right = 3,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 40,
	},
})

sbar.add("item", { position = "right", width = settings.group_paddings })

-- Date pill: single-item stacked day number over short month
local cal = sbar.add("item", "cal", {
	position = "right",
	update_freq = 60,
	width = 32,
	icon = {
		string = os.date("%d"):gsub("^0", ""),
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = -32,
		y_offset = 8,
	},
	label = {
		string = os.date("%b"),
		color = colors.sora.steel,
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Semibold"],
			size = 9.0,
		},
		width = 32,
		align = "center",
		padding_left = 0,
		padding_right = 0,
		y_offset = -7,
	},
	padding_left = 3,
	padding_right = 3,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 38,
	},
})

sbar.add("item", { position = "right", width = settings.group_paddings })

clock:subscribe({ "forced", "routine", "system_woke" }, function()
	clock:set({
		icon = { string = os.date("%H") },
		label = { string = os.date("%M") },
	})
end)

cal:subscribe({ "forced", "routine", "system_woke" }, function()
	cal:set({
		icon = { string = os.date("%d"):gsub("^0", "") },
		label = { string = os.date("%b") },
	})
end)
