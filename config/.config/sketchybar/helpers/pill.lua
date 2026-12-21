local settings = require("settings")

local M = {}

--- Creates a 4-item vertical-left bottom pill (bg, icon, label, gap).
--- Uses zero-width icon/label overlays with negative right padding to stack
--- two centered lines inside a single 38x38 background pill.
function M.add_bottom_pill(opts)
	local name = opts.name
	local bg = sbar.add("item", name .. ".bg", {
		position = "right",
		width = 38,
		update_freq = opts.update_freq,
		padding_left = 0,
		padding_right = 0,
		icon = { drawing = false },
		label = { drawing = false },
		background = {
			drawing = true,
			height = 38,
		},
	})

	-- Zero-width overlay anchored inside the 38px bg pill via negative padding_right
	local icon = sbar.add("item", name .. ".icon", {
		position = "right",
		width = 0,
		padding_left = 0,
		padding_right = opts.icon_pad_r,
		icon = {
			string = opts.icon_str,
			color = opts.icon_color,
			font = {
				family = opts.icon_font_family,
				style = opts.icon_font_style or settings.font.style_map["Bold"],
				size = opts.icon_size,
			},
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		label = { drawing = false },
		background = { drawing = false },
	})

	local label = sbar.add("item", name .. ".label", {
		position = "right",
		width = 0,
		padding_left = 0,
		padding_right = opts.label_pad_r,
		icon = { drawing = false },
		label = {
			string = opts.label_str,
			color = opts.label_color,
			font = {
				family = opts.label_font_family or settings.font.text,
				style = opts.label_font_style or settings.font.style_map["Bold"],
				size = opts.label_size,
			},
			padding_left = 0,
			padding_right = 0,
			align = "center",
		},
		background = { drawing = false },
	})

	-- Trailing spacer so adjacent right-anchored pills stay evenly separated
	sbar.add("item", name .. ".gap", {
		position = "right",
		width = 6,
		padding_left = 0,
		padding_right = 0,
		icon = { drawing = false },
		label = { drawing = false },
		background = { drawing = false },
	})

	return bg, icon, label
end

--- Subscribes multiple items to the same event(s) and handler.
function M.subscribe_all(items, events, fn)
	for _, item in ipairs(items) do
		item:subscribe(events, fn)
	end
end

return M
