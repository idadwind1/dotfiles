-- Shared defaults first, then personal overrides in the same topic order.
-- programs.lua is read by keybindings.lua.
local topics = {
  "monitors", "environment", "permissions", "appearance", "animations",
  "layouts", "misc", "layers", "input", "keybindings", "workspace-hold",
  "rules", "autostart",
}

for _, directory in ipairs({ "hyprland", "custom" }) do
  for _, topic in ipairs(topics) do
    require(directory .. "." .. topic)
  end
end
