local colors = require("colors")
local settings = require("settings")

local front_app = sbar.add("item", "front_app", {
	display = "active",
	icon = { drawing = false },
	label = {
		font = {
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
		color = colors.sora.steel,
		padding_left = 8,
	},
	updates = true,
})

front_app:subscribe("front_app_switched", function(env)
	front_app:set({ label = { string = env.INFO } })
end)

front_app:subscribe({ "forced", "system_woke" }, function()
	sbar.exec("aerospace list-windows --focused --format '%{app-name}' 2>/dev/null", function(result)
		local app = (result or ""):match("^[^\r\n]+")
		if app and app ~= "" then
			front_app:set({ label = { string = app } })
		end
	end)
end)
