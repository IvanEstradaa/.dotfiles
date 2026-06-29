-- menus.c script: https://github.com/FelixKratz/SketchyBar/discussions/12?sort=new#discussioncomment-14594183
local c = require("hs.canvas")
local screen = hs.screen.mainScreen():fullFrame()
local bar = c.new({ x = 0, y = 0, h = 43, w = screen.w }) -- Only displays at the top of the screen
-- brew
-- cpu
-- volume
-- space

function updateMenuBar()
	local currentTime = os.date("%a %m/%d %H:%M") -- Get the current time
	bar[3] = {
		type = "text",
		text = currentTime,                                          -- The text you want to display
		textSize = 17,                                               -- Font size
		textColor = { red = 1, green = 1, blue = 1, alpha = 1 },     -- Text color (white)
		textAlignment = "center",
		frame = { x = screen.w / 78 * 72, y = 21.5 / 2, w = 140, h = 43 }, -- Position and size of the text box
		trackMouseDown = true
	}
	local battery = hs.battery.percentage()
	bar[4] = {
		type = "text",
		text = battery .. "%",                                       -- The text you want to display
		textSize = 18,                                               -- Font size
		textColor = { red = 1, green = 1, blue = 1, alpha = 1 },     -- Text color (white)
		textAlignment = "center",
		frame = { x = screen.w / 78 * 68, y = 21.5 / 2, w = 130, h = 43 }, -- Position and size of the text box
		trackMouseDown = true
	}
	-- local currentapp = hs.application.frontmostApplication():title()
end

function initMenuBar()
	-- hs.execute("/usr/local/bin/menubar", true)
	-- hs.execute("(brew services restart menuanywhere) &", true)
	-- hs.alert.show(hs.canvas.windowLevels.desktopIcon)
	bar:level(24) -- 25 hide menubar, 24 is behind menubar, 0 is threated as app, 23 or lower position not respected by menubar
	bar[1] = {
		type = "rectangle",
		action = "fill",
		fillColor = { red = 0, green = 0, blue = 0, alpha = 1 },
		frame = { x = 0, y = 0, h = 43, w = screen.w },
		trackMouseDown = true
	}
	bar[2] = {
		type = "circle",
		-- action = "fill",
		fillColor = { red = 1, green = 1, blue = 1, alpha = 1 },
		radius = 8,
		center = { x = screen.w / 78, y = 21.5 },
		trackMouseDown = true
	}
	updateMenuBar()
	bar:show()

	bar:mouseCallback(function(obj, event, id, x, y)
		if id == 2 then
			local hammer = hs.application.frontmostApplication()
			hammer:hide()
			hs.eventtap.keyStroke({ "ctrl" }, "M")
			hs.timer.doAfter(0.01, function()
				hammer:unhide()
			end)
		elseif id == 3 then
			hs.reload()
		end
	end)
end
