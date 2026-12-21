local colors = require("colors")
local settings = require("settings")
local app_icons = require("helpers.app_icons")

local front_app = sbar.add("item", "front_app", {
	icon = {
		drawing = true,
		font = "sketchybar-app-font:Regular:15.0",
		color = colors.sora.steel,
		padding_left = 10,
		padding_right = 6,
	},
	label = {
		drawing = true,
		font = { family = settings.font.text, style = settings.font.style_map["Bold"], size = 12.0 },
		color = colors.white,
		padding_left = 0,
		padding_right = 10,
		max_chars = 18,
	},
	padding_left = 6,
	padding_right = 0,
	background = {
		drawing = true,
		height = 32,
	},
	updates = true,
})

local function set_app(name)
	if not name or name == "" then
		return
	end
	local glyph = app_icons[name] or app_icons["default"]
	front_app:set({
		icon = { string = glyph },
		label = { string = name },
	})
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
