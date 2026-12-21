local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local battery = sbar.add("item", "widgets.battery", {
	position = "right",
	update_freq = 120,
	icon = {
		string = icons.battery._100,
		color = colors.sora.sage,
		font = { style = settings.font.style_map["Regular"], size = 14.0 },
		padding_left = 10,
		padding_right = 4,
	},
	label = {
		string = "--%",
		color = colors.white,
		font = { family = settings.font.numbers, style = settings.font.style_map["Bold"], size = 11.0 },
		padding_left = 0,
		padding_right = 10,
	},
	padding_left = 3,
	padding_right = 3,
	background = {
		drawing = true,
		height = 32,
	},
})

battery:subscribe({ "routine", "power_source_change", "system_woke", "forced" }, function()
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

		battery:set({
			icon = { string = icon, color = color },
			label = { string = charge .. "%" },
		})
	end)
end)

battery:subscribe("mouse.clicked", function()
	sbar.exec("open 'x-apple.systempreferences:com.apple.preference.battery'")
end)
