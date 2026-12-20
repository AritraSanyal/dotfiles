local settings = require("settings")
local colors = require("colors")

-- Bottom spacing
sbar.add("item", { position = "right", width = 4 })

-- Clock pill (bottommost): stacked HH over MM
local clock_mm = sbar.add("item", "clock.mm", {
	position = "right",
	update_freq = 30,
	icon = { drawing = false },
	label = {
		string = os.date("%M"),
		color = colors.sora.primary,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		align = "center",
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 0,
	padding_right = 4,
	background = { drawing = false },
})

local clock_hh = sbar.add("item", "clock.hh", {
	position = "right",
	update_freq = 30,
	icon = { drawing = false },
	label = {
		string = os.date("%H"),
		color = colors.sora.primary,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		align = "center",
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 4,
	padding_right = 0,
	background = { drawing = false },
})

sbar.add("bracket", "clock.bracket", { clock_hh.name, clock_mm.name }, {
	background = {
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
	},
})

sbar.add("item", { position = "right", width = settings.group_paddings })

-- Date pill: stacked day number over short month
local cal_month = sbar.add("item", "cal.month", {
	position = "right",
	update_freq = 60,
	icon = { drawing = false },
	label = {
		string = os.date("%b"),
		color = colors.sora.steel,
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Semibold"],
			size = 9.0,
		},
		align = "center",
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 0,
	padding_right = 4,
	background = { drawing = false },
})

local cal_day = sbar.add("item", "cal.day", {
	position = "right",
	update_freq = 60,
	icon = { drawing = false },
	label = {
		string = os.date("%d"):gsub("^0", ""),
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
		align = "center",
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 4,
	padding_right = 0,
	background = { drawing = false },
})

sbar.add("bracket", "cal.bracket", { cal_day.name, cal_month.name }, {
	background = {
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
	},
})

sbar.add("item", { position = "right", width = settings.group_paddings })

clock_hh:subscribe({ "forced", "routine", "system_woke" }, function()
	clock_hh:set({ label = os.date("%H") })
	clock_mm:set({ label = os.date("%M") })
end)

cal_day:subscribe({ "forced", "routine", "system_woke" }, function()
	cal_day:set({ label = os.date("%d"):gsub("^0", "") })
	cal_month:set({ label = os.date("%b") })
end)
