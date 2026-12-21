require("items.apple")
require("items.spaces")
require("items.front_app")
require("items.calendar")
require("items.widgets")

-- Automatically switch between left bar and portrait top bar when displays change
local display_observer = sbar.add("item", "display_observer", {
	drawing = false,
	updates = true,
})

display_observer:subscribe({ "display_change", "system_woke", "forced" }, function(env)
	local sender = env.SENDER or "forced"
	sbar.exec('"$HOME/dotfiles/script/sync-bars" "' .. sender .. '" >>/tmp/sync-bars.log 2>&1')
end)
