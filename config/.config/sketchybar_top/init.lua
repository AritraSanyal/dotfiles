sbar = require("sketchybar")

-- Register as a separate Mach service so it runs alongside the main left bar
sbar.set_bar_name("sketchybar_top")

sbar.begin_config()
require("bar")
require("default")
require("items")
sbar.end_config()

sbar.event_loop()
