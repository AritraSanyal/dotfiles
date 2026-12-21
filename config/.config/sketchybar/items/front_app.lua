local colors = require("colors")
local app_icons = require("helpers.app_icons")

-- Active application icon pill (updates on focus switch, force reload, and wake)
local front_app = sbar.add("item", "front_app", {
	display = "active",
	width = 36,
	icon = {
		drawing = true,
		font = "sketchybar-app-font:Regular:15.0",
		color = colors.sora.steel,
		width = 36,
		padding_left = 0,
		padding_right = 0,
		align = "center",
	},
	label = { drawing = false },
	padding_left = 0,
	padding_right = 0,
	background = {
		drawing = true,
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

-- Query AeroSpace directly on reload/wake when front_app_switched hasn't fired
front_app:subscribe({ "forced", "system_woke" }, function()
	sbar.exec("aerospace list-windows --focused --format '%{app-name}' 2>/dev/null", function(result)
		local app = (result or ""):match("^[^\r\n]+")
		set_app(app)
	end)
end)
