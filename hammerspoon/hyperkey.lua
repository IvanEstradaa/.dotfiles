local subLayer = {}
local hyperKey = "F20"
local activeSubLayer = ""
local hyperTriggered = false

function singlePressHyper()
	if not hyperTriggered then
		toggleBorder(0, 0, 1, 1, "full")
		hs.execute("/usr/local/bin/remap")
	end
	hyperTriggered = false
end

subLayer["B"] = {
	["H"] = { url = "https://brew.sh/" },
	["D"] = { url = "https://doc.new/" },
	["C"] = { url = "https://chatgpt.com/" },
	["W"] = { url = "https://web.whatsapp.com/" },
}

subLayer["O"] = {
	["B"] = { app = "LibreWolf" },
	["M"] = { app = "Messages" },
	["E"] = { app = "FindMy" },
	["T"] = { app = "WezTerm" },
	["C"] = { app = "Calendar" },
	["V"] = { app = "'Visual Studio Code'" },
	["W"] = { app = "WhatsApp" },
	["S"] = { app = "Signal" },
	["F"] = { app = "LibreOffice" },
	["I"] = { app = "Safari" },
	["D"] = { app = "Dorion" },
	["G"] = { app = "'Google Chrome'" },
	["Z"] = { app = "FileZilla" },
}

subLayer["R"] = {
	["C"] = { url = "raycast://extensions/thomas/color-picker/pick-color" },
	["E"] = { url = "raycast://extensions/raycast/emoji-symbols/search-emoji-symbols" },
	["V"] = { url = "raycast://extensions/benekuehn/openvpn/toggle-last-profile" },
	["L"] = { url = "raycast://extensions/lardissone/raindrop-io/search" },
	["A"] = { url = "raycast://extensions/lardissone/raindrop-io/add" },
}

subLayer["S"] = {
	["H"] = { execute = "spotify_player playback previous" },
	["P"] = { execute = "spotify_player playback previous" },
	-- ["J"] = {url = "raycast://extensions/mattisssa/spotify-player/volumeDown"},
	-- ["K"] = {url = "raycast://extensions/mattisssa/spotify-player/volumeUp"},
	["L"] = { execute = "spotify_player next" },
	["N"] = { execute = "spotify_player playback next" },
	-- ["B"] = {url = "raycast://extensions/mattisssa/spotify-player/yourLibrary"},
	-- ["D"] = {url = "raycast://extensions/mattisssa/spotify-player/devices"},
	-- ["F"] = {url = "raycast://extensions/mattisssa/spotify-player/search"},
	["A"] = { execute = "spotify_player playback shuffle" },
	["R"] = { execute = "spotify_player playback repeat" },
	["M"] = { execute = "spotify_player like" },
	-- ["Q"] = {url = "raycast://extensions/mattisssa/spotify-player/queue"},
	["SPACE"] = { execute = "spotify_player playback play-pause" },
	-- ["N"] = {url = "raycast://extensions/mattisssa/spotify-player/nowPlaying"},
}

subLayer["T"] = {
	["C"] = { execute = "open -a WezTerm && source $HOME/.config/tmux/scripts/program.sh session signal signal" },
	["S"] = { execute = "open -a WezTerm && source $HOME/.config/tmux/scripts/program.sh session spotify spotify_player" },
	["W"] = { execute = "open -a WezTerm && source $HOME/.config/tmux/scripts/program.sh session whatsapp nchat" },
	["M"] = { execute = "open -a WezTerm && source $HOME/.config/tmux/scripts/program.sh session mail aerc" },
}

subLayer["C"] = {
	["U"] = { brightness = 6 },  -- Brightness increment
	["J"] = { brightness = -6 }, -- Brightness decrement
	["I"] = { volume = 6 },      -- Volume increment
	["K"] = { volume = -6 },     -- Volume decrement
	["B"] = { url = "x-apple.systempreferences:com.apple.preference.battery" },
	["L"] = { url = "x-apple.systempreferences:com.apple.Lock-Screen-Settings.extension" },
	["A"] = { url = "x-apple.systempreferences:com.apple.settings.Storage" },
	["S"] = { audioInput = "Toggle" },
}

subLayer["W"] = {
	["H"] = { window = "wleft()" },
	["J"] = { window = "wdown()" },
	["K"] = { window = "wup()" },
	["L"] = { window = "wright()" },
	["SPACE"] = { window = "wcenter()" },
}

subLayer["M"] = {
	["Q"] = { quit = "Quit hammerspoon" },
	["R"] = { reload = "Reload hammerspoon config" },
	["1"] = { execute = "source $HOME/.config/tmux/scripts/program.sh silent mcserver mcserver launch 0" }, -- Better handler if various instances
	["2"] = { execute = "source $HOME/.config/tmux/scripts/program.sh silent mcserver mcserver launch 1" },
	["3"] = { execute = "source $HOME/.config/tmux/scripts/program.sh silent mcserver mcserver launch 2" },
	["4"] = { execute = "source $HOME/.config/tmux/scripts/program.sh silent mcserver mcserver launch 3" },
}

-- subLayer["E"] = {
--     ["Z"] = {mods = {"cmd", "alt"}, key = "V", type = types.keyStroke},
-- }

function mouseLazyCenter()
	local frame = hs.window.focusedWindow():frame()
	-- Calculate the center of the window
	local centerX = frame.x + frame.w / 2
	local centerY = frame.y + frame.h / 2
	-- Move the mouse to the center of the window
	hs.mouse.setRelativePosition({ x = centerX, y = centerY })
end

listenForSubLayers = hs.eventtap.new({ hs.eventtap.event.types.keyDown, hs.eventtap.event.types.keyUp }, function(event)
	local key = string.upper(hs.keycodes.map[event:getKeyCode()])   -- Get the key from the key code event and convert to uppercase
	local keyUp = event:getType() == hs.eventtap.event.types.keyUp

	if keyUp then
		if key == hyperKey then
			activeSubLayer = ""
			listenForActions:stop()
			return false
		else
			return true
		end
	end

	if subLayer[key] and activeSubLayer == "" then
		activeSubLayer = key
		listenForActions:start()
		hyperTriggered = true
	end

	if activeSubLayer == "" then
		if key == "H" then
			hs.window.focusedWindow():focusWindowWest(nil, true, false)
		elseif key == "J" then
			hs.window.focusedWindow():focusWindowSouth(nil, true, false)
		elseif key == "K" then
			hs.window.focusedWindow():focusWindowNorth(nil, true, false)
		elseif key == "L" then
			hs.window.focusedWindow():focusWindowEast(nil, true, false)
		end
		mouseLazyCenter()
		hyperTriggered = true
	end

	if key then   -- If the key is not nil, then continue the event propagation
		return true
	end

	event:stopPropagation()
end)

listenForActions = hs.eventtap.new({ hs.eventtap.event.types.keyDown, hs.eventtap.event.types.keyUp }, function(event)
	local key = string.upper(hs.keycodes.map[event:getKeyCode()])   -- Get the key from the key code event and convert to uppercase
	local action = subLayer[activeSubLayer][key]
	local keyUps = event:getType() == hs.eventtap.event.types.keyUp

	-- if activeSubLayer == "" then listenForActions:stop() return false end

	if keyUps then
		if key == hyperKey then
			activeSubLayer = ""
			listenForActions:stop()
			listenForSubLayers:stop()
		end
		if key == activeSubLayer then
			activeSubLayer = ""
			deleteBar()
			listenForActions:stop()
		end
		return false
	end

	if action then
		if action.app then
			hs.execute("open -a " .. action.app)
			mouseLazyCenter()
		elseif action.url then
			hs.execute("open " .. action.url)
		elseif action.brightness then
			hs.brightness.set(hs.brightness.get() + action.brightness)
			createBar(hs.brightness.get() / 100)
		elseif action.volume then
			local new = hs.audiodevice.defaultOutputDevice():volume() + action.volume
			if new < 0 then
				hs.audiodevice.defaultOutputDevice():setMuted(true)
			else
				hs.audiodevice.defaultOutputDevice():setMuted(false)
			end
			hs.audiodevice.defaultOutputDevice():setVolume(new)
			createBar(new / 100)
		elseif action.window then
			if action.window == "wright()" then
				wright()
			elseif action.window == "wleft()" then
				wleft()
			elseif action.window == "wup()" then
				wup()
			elseif action.window == "wdown()" then
				wdown()
			elseif action.window == "wcenter()" then
				wcenter()
			end
		elseif action.keys then
			hs.execute("" .. " " .. action.keys)
		elseif action.code then
			hs.execute("${EDITOR:-vi}" .. action.code)
		elseif action.execute then
			hs.execute(action.execute, true)
		elseif action.audioInput then
			local inputDevice = hs.audiodevice.defaultInputDevice()
			if inputDevice:muted() then
				inputDevice:setMuted(false)
				deleteBorder()
			else
				inputDevice:setMuted(true)
				createBorder(1, 0, 0, 1, "full")
			end
		elseif action.quit then
			-- hs.timer.usleep(500000) -- wait 0.5 seconds
			hs.execute("(pkill -f Hammerspoon)&", true)
		elseif action.reload then
			hs.reload()
		end
	end

	if key then   -- If the key is not nil, then continue the event propagation
		return true
	end

	event:stopPropagation()
end)

pressedHyper = function() listenForSubLayers:start(); updateMenuBar(); end
releasedHyper = function()
	listenForSubLayers:stop(); singlePressHyper(); deleteBar();
end

hs.hotkey.bind({}, hyperKey, pressedHyper, releasedHyper)
