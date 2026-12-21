-- Reads active theme from ~/.config/theme/current ("sora" | "mocha")
local function read_theme()
	local f = io.open(os.getenv("HOME") .. "/.config/theme/current", "r")
	if not f then
		return "sora"
	end
	local name = (f:read("*l") or ""):gsub("%s+", "")
	f:close()
	return name == "mocha" and "mocha" or "sora"
end

local theme = read_theme()

-- INFO:
-- for colors in hex format a color is represented by
-- 0xAARRGGBB, 0xff is 100% solid and cc is 0.8 opaque

local themes = {
	-- Exact Sora palette from aejkatappaja/dotfiles/sketchybar/colors.lua
	sora = {
		black = 0xff0e1018,
		white = 0xffc8d0e0,
		red = 0xffc46c78,
		green = 0xff90c8a0,
		blue = 0xff80c8e0,
		yellow = 0xffd4b878,
		orange = 0xffd0a888,
		magenta = 0xffb0a0d8,
		grey = 0xff586478,
		shadow = 0xff0a0c12,

		accent = {
			cyan = 0xff80c8e0,
			purple = 0xffb0a0d8,
			sage = 0xff90c8a0,
			rose = 0xffd0909c,
			gold = 0xffd4b878,
			peach = 0xffd0a888,
			teal = 0xff78b8b0,
			steel = 0xff8898b8,
			primary = 0xff80c8e0,
		},

		semantic = {
			error = 0xffc46c78,
			warn = 0xffd0a888,
			ok = 0xff90c8a0,
			info = 0xff80c8e0,
		},

		highlight = 0xff8898b8,
		bar = { bg = 0xff0e1018, border = 0xff222838 },
		popup = { bg = 0xc014161e, border = 0xff586478 },
		bg1 = 0xff1e2430,
		bg2 = 0xff222838,
	},

	-- Matching Catppuccin Mocha palette
	mocha = {
		black = 0xff1e1e2e,
		white = 0xffcdd6f4,
		red = 0xfff38ba8,
		green = 0xffa6e3a1,
		blue = 0xff89b4fa,
		yellow = 0xfff9e2af,
		orange = 0xfffab387,
		magenta = 0xffcba6f7,
		grey = 0xff6c7086,
		shadow = 0xff11111b,

		accent = {
			cyan = 0xff89dceb,
			purple = 0xffcba6f7,
			sage = 0xffa6e3a1,
			rose = 0xfff38ba8,
			gold = 0xfff9e2af,
			peach = 0xfffab387,
			teal = 0xff94e2d5,
			steel = 0xff9399b2,
			primary = 0xffcba6f7,
		},

		semantic = {
			error = 0xfff38ba8,
			warn = 0xfffab387,
			ok = 0xffa6e3a1,
			info = 0xff89b4fa,
		},

		highlight = 0xffcba6f7,
		bar = { bg = 0xff1e1e2e, border = 0xff313244 },
		popup = { bg = 0xc0181825, border = 0xff6c7086 },
		bg1 = 0xff313244,
		bg2 = 0xff45475a,
	},
}

local t = themes[theme] or themes.sora

return {
	black = t.black,
	white = t.white,
	red = t.red,
	green = t.green,
	blue = t.blue,
	yellow = t.yellow,
	orange = t.orange,
	magenta = t.magenta,
	grey = t.grey,
	shadow = t.shadow,
	transparent = 0x00000000,

	sora = t.accent,
	semantic = t.semantic,
	highlight = t.highlight,
	bar = t.bar,
	popup = t.popup,
	bg1 = t.bg1,
	bg2 = t.bg2,

	with_alpha = function(color, alpha)
		if alpha > 1.0 or alpha < 0.0 then
			return color
		end
		return (color & 0x00ffffff) | (math.floor(alpha * 255.0) << 24)
	end,
}
