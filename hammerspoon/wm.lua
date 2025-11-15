-- https://github.com/jwkvam/hammerspoon-config/blob/645347eb5419d7524eb4463cada0689dd6eaecd5/init.lua#L203C1-L207C87
-- Possible fix for librewolf? https://github.com/Hammerspoon/hammerspoon/issues/3224

local blacklist = 'Finder|Raycast|Hammerspoon|Notification Center|Calendar|Reminders|Preview|FaceTime|SecurityAgent|settings|Nextcloud|Shortcuts|OpenVPN|Notification|coreautha|osascript|System Settings'

function wleft()
	local screen = hs.screen.mainScreen():frame()
	local frame = hs.geometry.rect((screen.w)/2-(screen.w*0.857)/2, (screen.h-screen.h*0.857)/2+19, (screen.w*0.857)/2, screen.h*0.857)
	local window = hs.window.focusedWindow()
	if window then
		window:setFrameInScreenBounds(frame, 0)
		window:move(frame, nil, false, 0)
	end
end

function wright()
	local screen = hs.screen.mainScreen():frame()
	local frame = hs.geometry.rect((screen.w)/2, (screen.h-screen.h*0.857)/2+19, (screen.w*0.857)/2, screen.h*0.857)
	local window = hs.window.focusedWindow()
	if window then
		window:setFrameInScreenBounds(frame, 0)
		window:move(frame, nil, false, 0)
	end
end

function wup()
	local screen = hs.screen.mainScreen():frame()
	local frame = hs.geometry.rect((screen.w)/2-(screen.w*0.857)/2, (screen.h-screen.h*0.857)/2+19, screen.w*0.857, (screen.h*0.857)/2)
	local window = hs.window.focusedWindow()
	if window then
		window:setFrameInScreenBounds(frame, 0)
		window:move(frame, nil, false, 0)
	end
end

function wdown()
	local screen = hs.screen.mainScreen():frame()
	local frame = hs.geometry.rect((screen.w)/2-(screen.w*0.857)/2, (screen.h)/2+19, screen.w*0.857, (screen.h*0.857)/2)
	local window = hs.window.focusedWindow()
	if window then
		window:setFrameInScreenBounds(frame, 0)
		window:move(frame, nil, false, 0)
	end
end

function wcenter()
	local appName = hs.application.frontmostApplication():title()
	if not string.match(blacklist, appName) then
		local screen = hs.screen.mainScreen():frame()
		local frame = hs.geometry.rect(0, 0, screen.w*0.857, screen.h*0.857)
		local window = hs.window.focusedWindow()
		if window then
			window:setFrameInScreenBounds(frame, 0)
			window:centerOnScreen(nil, true, 0)
		else
			hs.alert.show("Error. No window: " .. appName)
		end
	end
end

function winit()
	local allWindows = hs.window.allWindows()
	for _, window in ipairs(allWindows) do
			window:focus()
			wcenter()
			hs.timer.usleep(50000)
	end
end

allwindows = hs.window.filter.new(nil)
allwindows:subscribe(hs.window.filter.windowCreated, function () wcenter() end)
-- allwindows:subscribe(hs.window.filter.windowFocused, function () redrawBorder() end)
-- allwindows:subscribe(hs.window.filter.windowMoved, function () redrawBorder() end)
-- allwindows:subscribe(hs.window.filter.windowUnfocused, function () redrawBorder() end)


-- local screen = hs.screen.mainScreen():fullFrame()
-- local orientation = {}
-- orientation["left"]= {x = 0, y = 0}
-- orientation["right"]= {x = screen.w, y = 0}
--
-- function windowManagement(type, n)
--
--     hs.window.focusedWindow():move(hs.geometry.rect(orientation[type].x, orientation[type].y, screen.w * (n / 4), screen.h),nil,true,0) -- If usin percentages instead of clicks
--     -- hs.window.focusedWindow():move(hs.geometry.rect(orientation[type].x, orientation[type].y, screen.w * (size/100), screen.h),nil,true,0) -- If usin percentages instead of clicks
--
-- end


-- hs.application.launchOrFocus("Finder")
-- hs.application.find("Finder"):kill()

-- local blacklist = 'Finder|Calendar|Reminders|Dis|Activi|Previ|Facetime|SecurityAgent|settings|Nextcloud|Shortcuts|OpenVPN|Notification|coreautha|osascript|launcher'
--
-- local function applicationWatcher(appName, eventType, appObject)
-- 	if (eventType == hs.application.watcher.launched) then
-- 		if not string.match(blacklist, appName) then
-- 			local screen = hs.screen.mainScreen():frame()
-- 			local frame = hs.geometry.rect(0, 0, screen.w*0.857, screen.h*0.857)
-- 			if appName == "Wezterm" then
-- 				frame = hs.geometry.rect(0, 0, screen.w*0.85, screen.h*0.85)
-- 			end
-- 			local window = appObject:focusedWindow()
-- 			if window then
-- 				window:setFrameInScreenBounds(frame, 0):centerOnScreen(nil, true, 0)
-- 			else
-- 				hs.alert.show("Error. No window: " .. appName)
-- 			end
-- 		end
-- 	end
-- end
-- local appWatcher = hs.application.watcher.new(applicationWatcher)
-- appWatcher:start()

--local mousePos = hs.mouse.getRelativePosition(frame)
--hs.console.printStyledtext("Mouse position: " .. mousePos.x .. ", " .. mousePos.y)
