local mainMod = "SUPER" -- Sets "Windows" key as main modifier
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call powerMenu toggle"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd('qs -n -p "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/lockscreen.qml"'))

local programs = require("hyprland.programs")
local overrides = require("custom.programs")
if type(overrides) == "table" then
  for name, command in pairs(overrides) do programs[name] = command end
end

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(programs.terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(programs.fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(programs.run_menu))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(programs.browser))
hl.bind("alt + space", hl.dsp.exec_cmd(programs.drun_menu))

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- Media shortcuts control the same player shown in the widget.
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call desktop toggleWidgets"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call songPopup preview"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call songPopup next"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call songPopup previous"))
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call songPopup togglePlaying"))
hl.bind(
	mainMod .. " + V",
	hl.dsp.exec_cmd([[
  PATH="$HOME/.local/bin:$PATH"
  item=$(cliphist list | rofi -dmenu -p Clipboard -theme-str 'entry { placeholder: "Search"; }') || exit 0
  [ -n "$item" ] || exit 0
  printf '%s\n' "$item" | cliphist decode | wl-copy
]])
)
hl.bind(mainMod .. " + ALT + space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, function()
		hl.dispatch(hl.dsp.focus({ workspace = i }))
		hl.exec_cmd("/usr/bin/quickshell ipc call workspacePopup switched")
	end)
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:magic", follow = false }))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/capture-region"'))
hl.bind("Print", hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/capture-region"'))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/record-region"'))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/hyprpicker" --autocopy'))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/adjust-brightness" up'),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd('"${XDG_CONFIG_HOME:-$HOME/.config}/hypr/tools/adjust-brightness" down'),
	{ locked = true, repeating = true }
)

hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call adjustment battery"))

-- Quickshell notifications
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call notifications toggleDnd"))

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Current group of ten workspaces in the shared popup.

hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call workspacePopup preview"))

hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call adjustment clock"))

hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call trayPopup showTray"))

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("/usr/bin/quickshell ipc call notifications toggleCenter"))

-- Desktop zoom on the US keyboard's +/= and - keys.
local function zoomBy(step)
    local current = hl.get_config("cursor.zoom_factor")
    hl.config({ cursor = { zoom_factor = math.max(1, current + step) } })
end
hl.bind(mainMod .. " + equal", function() zoomBy(0.25) end)
hl.bind(mainMod .. " + SHIFT + equal", function() zoomBy(0.25) end)
hl.bind(mainMod .. " + minus", function() zoomBy(-0.25) end)
