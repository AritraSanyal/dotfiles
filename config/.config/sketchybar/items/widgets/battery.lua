local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local battery_label = sbar.add("item", "widgets.battery.label", {
	position = "right",
	icon = { drawing = false },
	label = {
		string = "--%",
		color = colors.white,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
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

local battery_icon = sbar.add("item", "widgets.battery.icon", {
	position = "right",
	update_freq = 120,
	icon = {
		string = icons.battery._100,
		color = colors.sora.sage,
		font = {
			style = settings.font.style_map["Regular"],
			size = 13.0,
		},
		align = "center",
		padding_left = 0,
		padding_right = 0,
	},
	label = { drawing = false },
	padding_left = 4,
	padding_right = 0,
	background = { drawing = false },
})

sbar.add("bracket", "widgets.battery.bracket", {
	battery_icon.name,
	battery_label.name,
}, {
	background = {
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
	},
})

sbar.add("item", "widgets.battery.padding", {
	position = "right",
	width = settings.group_paddings,
})

battery_icon:subscribe({ "routine", "power_source_change", "system_woke", "forced" }, function()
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

for _, item in ipairs({ battery_icon, battery_label }) do
	item:subscribe("mouse.clicked", open_battery)
end
