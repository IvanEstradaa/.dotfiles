hs.ipc.cliInstall() -- Install the Hammerspoon CLI tool

local function safeRequire(moduleName) -- handle missing .lua modules
    local ok, result = pcall(require, moduleName)
    if not ok then print("Module '" .. moduleName .. "' not found, skipping.") end
    return ok and result or nil
end

safeRequire("hyperkey")
safeRequire("scroll")
safeRequire("border")
safeRequire("bar")
safeRequire("click")
safeRequire("menubar")
safeRequire("wm")
safeRequire("nextcloudFile") --

os.execute("/usr/local/bin/hammerspoond &") -- using os instead of hs: https://github.com/Hammerspoon/hammerspoon/issues/841#issuecomment-198421292


function checkFinder()
	local finder = hs.application.find("Finder")
	local wcount = finder:allWindows()
	if #wcount == 0 then
		finder:kill()
	end
end

-- Start apps and close finder, run only once
function boot()
	hs.application.find("Raycast"):hide()

	-- hs.application.launchOrFocus("OpenVPN Connect")
	-- hs.timer.usleep(1000000) -- wait 1 second
	-- hs.eventtap.keyStroke({}, "SPACE")
	-- hs.eventtap.keyStroke({ "cmd" }, "W")

	local finder = hs.application.find("Finder")
	if not finder then
		return
	end
	finder:kill()

	hs.application.launchOrFocus("Wezterm")
	wcenter()
end

function copypaste()
	hs.eventtap.keyStroke({}, "Q")
	hs.eventtap.keyStroke({}, "DELETE")
	hs.timer.usleep(15000) -- wait 0.015 seconds
	hs.eventtap.keyStroke({ "cmd" }, "V")
	hs.eventtap.keyStroke({}, "up")
	hs.eventtap.keyStroke({}, "RETURN")
end

hs.hotkey.bind({}, "F19", startClick, nil, startScroll)

hs.hotkey.bind({ "cmd", "alt" }, "V", function()
	hs.application.launchOrFocus("Preview")
	hs.timer.doAfter(0.01, function()
		hs.eventtap.keyStroke({ "cmd" }, "N")
	end)
end)

-- Disable Cmd + H
-- hs.hotkey.bind({"cmd"}, "H", function()
--   -- Do nothing instead of hiding the app
-- end)

-- Disable Cmd + M
hs.hotkey.bind({ "cmd" }, "M", function()
	-- Do nothing instead of minimizing the app
end)

-- Press Cmd+Q twice to quit
local quitModal = hs.hotkey.modal.new("cmd", "Q")

function quitModal:entered()
	createBorder(1, 0, 0, 1, "dynamic")
	hs.timer.doAfter(0.25, function()
		quitModal:exit(); deleteBorder()
	end)
end

local function doQuit()
	deleteBorder()
	hs.application.frontmostApplication():kill()
	quitModal:exit()
end

quitModal:bind("cmd", "Q", doQuit)
--

-- Reload config alert
hs.alert.show("Config loaded")
