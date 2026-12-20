local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local battery_bg = sbar.add("item", "widgets.battery.bg", {
	position = "right",
	update_freq = 120,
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

local battery_icon = sbar.add("item", "widgets.battery.icon", {
	position = "right",
	width = 0,
	padding_left = 0,
	padding_right = -18,
	icon = {
		string = icons.battery._100,
		color = colors.sora.sage,
		font = {
			style = settings.font.style_map["Regular"],
			size = 13.0,
		},
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	label = { drawing = false },
	background = { drawing = false },
})

local battery_label = sbar.add("item", "widgets.battery.label", {
	position = "right",
	width = 0,
	padding_left = 0,
	padding_right = -33,
	icon = { drawing = false },
	label = {
		string = "--%",
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 9.0,
		},
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	background = { drawing = false },
})

sbar.add("item", "widgets.battery.gap", {
	position = "right",
	width = 6,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false },
	label = { drawing = false },
	background = { drawing = false },
})

battery_bg:subscribe({ "routine", "power_source_change", "system_woke", "forced" }, function()
	sbar.exec("pmset -g batt", function(batt_info)
		local found, _, charge = batt_info:find("(%d+)%%")
		if not found then
			return
		end
		charge = tonumber(charge)
		local charging = batt_info:find("AC Power") ~= nil

		local icon = icons.battery._0
		local color = colors.semantic.error

		if charging then
			icon = icons.battery.charging
			color = colors.sora.sage
		elseif charge > 80 then
			icon = icons.battery._100
			color = colors.sora.sage
		elseif charge > 60 then
			icon = icons.battery._75
			color = colors.sora.sage
		elseif charge > 40 then
			icon = icons.battery._50
			color = colors.sora.gold
		elseif charge > 20 then
			icon = icons.battery._25
			color = colors.semantic.warn
		end

		local lead = charge < 10 and "0" or ""
		battery_icon:set({ icon = { string = icon, color = color } })
		battery_label:set({ label = { string = lead .. charge .. "%" } })
	end)
end)

local function open_battery()
	sbar.exec("open 'x-apple.systempreferences:com.apple.preference.battery'")
end

for _, item in ipairs({ battery_bg, battery_icon, battery_label }) do
	item:subscribe("mouse.clicked", open_battery)
end
