-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Wayland preference for Electron versions that support this variable.
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Smooth scaling for applications that still use XWayland.
hl.config({ xwayland = { use_nearest_neighbor = false } })

-- Use the selected Kvantum theme for Qt Widgets when the style is installed.
local kvantum = io.open("/usr/lib/qt6/plugins/styles/libkvantum.so", "r")
if kvantum then
  kvantum:close()
  hl.env("QT_STYLE_OVERRIDE", "kvantum")
end
