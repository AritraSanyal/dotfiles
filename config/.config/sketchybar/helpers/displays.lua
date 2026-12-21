-- Reads bar display assignments written by script/sync-bars so bars boot directly
-- onto their target display(s) without briefly flashing on the wrong monitor.
local M = {}

local STATE_FILE = os.getenv("HOME") .. "/.cache/sketchybar/displays"

function M.get(key, fallback)
	local f = io.open(STATE_FILE, "r")
	if not f then
		return fallback or "all"
	end
	for line in f:lines() do
		local k, v = line:match("^([^=]+)=(.+)$")
		if k == key then
			f:close()
			return v:gsub("%s+", "")
		end
	end
	f:close()
	return fallback or "all"
end

return M
