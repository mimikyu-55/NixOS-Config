hl.config({
    general = { layout = "scrolling" },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move" })
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

hl.bind("SUPER + left",          hl.dsp.layout("focus l"))
hl.bind("SUPER + right",         hl.dsp.layout("focus r"))
hl.bind("SUPER + SHIFT + left",  hl.dsp.layout("swapcol l"))
hl.bind("SUPER + SHIFT + right", hl.dsp.layout("swapcol r"))
hl.bind("SUPER + R",             hl.dsp.layout("colresize +conf"))
