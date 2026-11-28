-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
  general = {
    gaps_in          = 3,
    gaps_out         = 10,

    border_size      = 3,

    col              = {
      active_border   = "rgba(f4b8e4ff)",
      inactive_border = "rgba(414559aa)",
    },

    -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
    resize_on_border = false,

    -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
    allow_tearing    = false,

    layout           = "dwindle",
  },

  decoration = {
    rounding           = 10,
    rounding_power     = 2,

    -- Change transparency of focused and unfocused windows
    active_opacity     = 0.9,
    inactive_opacity   = 0.9,
    fullscreen_opacity = 1,

    shadow             = {
      enabled      = true,
      range        = 4,
      render_power = 3,
      color        = 0xee1a1a1a,
    },

    blur               = {
      enabled  = true,
      size     = 2,
      passes   = 2,
      vibrancy = 0,
      -- brightness = 0.5
    },
  },

  animations = {
    enabled = true,
  },
})
