local colors = require("colors")
local app_icons = require("helpers.app_icons")

local front_app = sbar.add("item", "front_app", {
	display = "active",
	width = 32,
	icon = {
		drawing = true,
		font = "sketchybar-app-font:Regular:15.0",
		color = colors.sora.steel,
		width = 32,
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	label = { drawing = false },
	padding_left = 4,
	padding_right = 4,
	background = {
		drawing = true,
		color = colors.bar.bg,
		border_color = colors.bg2,
		border_width = 2,
		corner_radius = 9,
		height = 30,
	},
	updates = true,
})

local function set_app(name)
	if not name or name == "" then
		return
	end
	local glyph = app_icons[name] or app_icons["default"]
	front_app:set({ icon = { string = glyph } })
end

front_app:subscribe("front_app_switched", function(env)
	set_app(env.INFO)
end)

front_app:subscribe({ "forced", "system_woke" }, function()
	sbar.exec("aerospace list-windows --focused --format '%{app-name}' 2>/dev/null", function(result)
		local app = (result or ""):match("^[^\r\n]+")
		set_app(app)
	end)
end)
