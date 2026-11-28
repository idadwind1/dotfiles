-- Observe input without consuming keys or relying on release-only bindings.
local held = {}
local generation = 0
local shown = false
local super = { [133] = true, [134] = true } -- XKB Super_L / Super_R
local ipc = "/usr/bin/quickshell ipc call workspacePopup "

local function cancel()
  generation = generation + 1

end

hl.on("input.keyboard.key", function(code, _, state)
  if state == 2 then return end
  if state == 0 then
    held[code] = nil
    if super[code] and not (held[133] or held[134]) then
      cancel()
      shown = false
      hl.exec_cmd(ipc .. "release gesture")
    end
    return
  end

  if super[code] and not (held[133] or held[134]) then
    hl.exec_cmd(ipc .. "winPressed")
  end
  held[code] = true
  if shown then return end
  cancel()
  if not super[code] then return end
  for key in pairs(held) do
    if not super[key] then return end
  end

  local token = generation
  hl.timer(function()
    if token ~= generation or not ((held[133] and hl.is_key_down(133)) or (held[134] and hl.is_key_down(134))) then return end
    shown = true
    hl.exec_cmd(ipc .. "hold gesture")
  end, { timeout = 500, type = "oneshot" })
end)
