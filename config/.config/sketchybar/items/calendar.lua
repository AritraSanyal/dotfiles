local settings = require("settings")
local colors = require("colors")

-- Verified position=left formula for `right`-anchored items (bottom-to-top):
-- bg    (width=38, bg.height=38, pad=0) -> spans [Y, Y+38].
-- icon  (width=0, pad_r=-18)            -> Y + 7 (top half inside pill).
-- label (width=0, pad_r=-32)            -> Y + 21 (bottom half inside pill).
-- gap   (width=6)                       -> clean 6px gap before next pill above.
local function add_bottom_pill(name, icon_str, icon_color, icon_size, label_str, label_color, label_size, icon_pad_r, label_pad_r)
	local bg = sbar.add("item", name .. ".bg", {
		position = "right",
		width = 38,
		padding_left = 0,
		padding_right = 0,
		icon = { drawing = false },
		label = { drawing = false },
		background = {
			drawing = true,
			color = colors.bar.bg,
			border_color = colors.bg2,
			border_width = 2,
			corner_radius = 9,
			height = 38,
		},
	})

	local icon = sbar.add("item", name .. ".icon", {
		position = "right",
		width = 0,
		padding_left = 0,
		padding_right = icon_pad_r,
		icon = {
			string = icon_str,
			color = icon_color,
			font = {
				family = settings.font.numbers,
				style = settings.font.style_map["Bold"],
				size = icon_size,
			},
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		label = { drawing = false },
		background = { drawing = false },
	})

	local label = sbar.add("item", name .. ".label", {
		position = "right",
		width = 0,
		padding_left = 0,
		padding_right = label_pad_r,
		icon = { drawing = false },
		label = {
			string = label_str,
			color = label_color,
			font = {
				family = settings.font.text,
				style = settings.font.style_map["Bold"],
				size = label_size,
			},
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		background = { drawing = false },
	})

	sbar.add("item", name .. ".gap", {
		position = "right",
		width = 6,
		padding_left = 0,
		padding_right = 0,
		icon = { drawing = false },
		label = { drawing = false },
		background = { drawing = false },
	})

	return bg, icon, label
end

-- Bottom spacing
sbar.add("item", { position = "right", width = 6, padding_left = 0, padding_right = 0, background = { drawing = false } })

-- Clock pill (bottommost): HH over MM
local clock_bg, clock_hh, clock_mm = add_bottom_pill(
	"clock",
	os.date("%H"),
	colors.sora.primary,
	13.0,
	os.date("%M"),
	colors.sora.primary,
	13.0,
	-17,
	-31
)
clock_bg:set({ update_freq = 30 })

-- Date pill: day over short month
local cal_bg, cal_day, cal_month = add_bottom_pill(
	"cal",
	os.date("%d"):gsub("^0", ""),
	colors.white,
	12.0,
	os.date("%b"),
	colors.sora.steel,
	9.0,
	-18,
	-33
)
cal_bg:set({ update_freq = 60 })

clock_bg:subscribe({ "forced", "routine", "system_woke" }, function()
	clock_hh:set({ icon = { string = os.date("%H") } })
	clock_mm:set({ label = { string = os.date("%M") } })
end)

cal_bg:subscribe({ "forced", "routine", "system_woke" }, function()
	cal_day:set({ icon = { string = os.date("%d"):gsub("^0", "") } })
	cal_month:set({ label = { string = os.date("%b") } })
end)
