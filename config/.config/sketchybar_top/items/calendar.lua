local colors = require("colors")
local settings = require("settings")

-- Clock + date in a single horizontal pill on the right
local calendar = sbar.add("item", "calendar", {
	position = "right",
	update_freq = 30,
	icon = {
		string = os.date("%a %d %b"),
		color = colors.sora.steel,
		font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 11.0 },
		padding_left = 10,
		padding_right = 6,
	},
	label = {
		string = os.date("%H:%M"),
		color = colors.sora.primary,
		font = { family = settings.font.numbers, style = settings.font.style_map["Bold"], size = 12.0 },
		padding_left = 0,
		padding_right = 10,
	},
	padding_left = 3,
	padding_right = 0,
	background = {
		drawing = true,
		height = 32,
	},
})

local last_date = os.date("%Y%m%d")

calendar:subscribe({ "forced", "routine", "system_woke" }, function(env)
	calendar:set({ label = { string = os.date("%H:%M") } })

	local today = os.date("%Y%m%d")
	if today ~= last_date or env.SENDER == "forced" or env.SENDER == "system_woke" then
		last_date = today
		calendar:set({ icon = { string = os.date("%a %d %b") } })
	end
end)
