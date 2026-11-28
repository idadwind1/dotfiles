-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.35, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("decel", { type = "bezier", points = { { 0.1, 1 }, { 0, 1 } } })
hl.curve("accel", { type = "bezier", points = { { 1, 0 }, { 0.9, 0 } } })
hl.curve("emphasizedDecel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("emphasizedAccel", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })

-- General
hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })

-- Windows
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "emphasizedDecel" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "quick", style = "slide top" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "emphasizedDecel", style = "popin 87%" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "emphasizedDecel" })

-- Layers
hl.animation({ leaf = "layers", enabled = true, speed = 4, bezier = "easeOutQuint", style = "slide" })

-- Workspaces
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "decel", style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = 5, bezier = "emphasizedDecel", style = "slidevert" })
hl.animation({
	leaf = "specialWorkspaceOut",
	enabled = true,
	speed = 2,
	bezier = "emphasizedAccel",
	style = "slidevert",
})

-- Zoom
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 2, bezier = "quick" })
