local settings = require("settings")
local colors = require("colors")
local pill = require("helpers.pill")

-- Bottom spacing
sbar.add("item", { position = "right", width = 6, padding_left = 0, padding_right = 0, background = { drawing = false } })

-- Clock pill (bottommost): HH over MM
local clock_bg, clock_hh, clock_mm = pill.add_bottom_pill({
	name = "clock",
	update_freq = 30,
	icon_str = os.date("%H"),
	icon_color = colors.sora.primary,
	icon_font_family = settings.font.numbers,
	icon_size = 13.0,
	icon_pad_r = -17,
	label_str = os.date("%M"),
	label_color = colors.sora.primary,
	label_size = 13.0,
	label_pad_r = -31,
})

-- Date pill: day over short month
local _, cal_day, cal_month = pill.add_bottom_pill({
	name = "cal",
	icon_str = os.date("%d"):gsub("^0", ""),
	icon_color = colors.white,
	icon_font_family = settings.font.numbers,
	icon_size = 12.0,
	icon_pad_r = -18,
	label_str = os.date("%b"),
	label_color = colors.sora.steel,
	label_size = 9.0,
	label_pad_r = -33,
})

-- Track last rendered date so cal_day/cal_month only update at midnight or reload/wake
local last_date = os.date("%Y%m%d")

-- Single 30s timer drives both clock and date pills to avoid redundant wakeups
clock_bg:subscribe({ "forced", "routine", "system_woke" }, function(env)
	clock_hh:set({ icon = { string = os.date("%H") } })
	clock_mm:set({ label = { string = os.date("%M") } })

	local today = os.date("%Y%m%d")
	if today ~= last_date or env.SENDER == "forced" or env.SENDER == "system_woke" then
		last_date = today
		cal_day:set({ icon = { string = os.date("%d"):gsub("^0", "") } })
		cal_month:set({ label = { string = os.date("%b") } })
	end
end)
