local colors = require("colors")
local icons = require("icons")
local settings = require("settings")
local pill = require("helpers.pill")

-- Battery pill: polls pmset every 120s and reacts immediately to AC/wake events
local battery_bg, battery_icon, battery_label = pill.add_bottom_pill({
	name = "widgets.battery",
	update_freq = 120,
	icon_str = icons.battery._100,
	icon_color = colors.sora.sage,
	icon_font_style = settings.font.style_map["Regular"],
	icon_size = 13.0,
	icon_pad_r = -18,
	label_str = "--%",
	label_color = colors.white,
	label_font_family = settings.font.numbers,
	label_size = 9.0,
	label_pad_r = -33,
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

		-- Zero-pad single-digit percentages so two-line pill alignment stays centered
		local lead = charge < 10 and "0" or ""
		battery_icon:set({ icon = { string = icon, color = color } })
		battery_label:set({ label = { string = lead .. charge .. "%" } })
	end)
end)

local function open_battery()
	sbar.exec("open 'x-apple.systempreferences:com.apple.preference.battery'")
end

pill.subscribe_all({ battery_bg, battery_icon, battery_label }, "mouse.clicked", open_battery)
