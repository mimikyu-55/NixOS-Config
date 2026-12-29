hl.config({
    general = { layout = "scrolling" },
    scrolling = {
        fullscreen_on_one_column = true,
        column_width = 0.75,
        focus_fit_method = 0
    }
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move", scale = -1 })
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })

hl.bind("SUPER + left",          hl.dsp.layout("focus l"))
hl.bind("SUPER + right",         hl.dsp.layout("focus r"))
hl.bind("SUPER + SHIFT + left",  hl.dsp.layout("swapcol l"))
hl.bind("SUPER + SHIFT + right", hl.dsp.layout("swapcol r"))
hl.bind("SUPER + R",             hl.dsp.layout("colresize +conf"))
