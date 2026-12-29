-------------------
---- AUTOSTART ----
-------------------

local startupPopups = { workspace = "special:startup silent" }

hl.on("hyprland.start", function()
    -- hl.exec_cmd("hyprpaper")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("protonvpn-app")
    hl.exec_cmd("discord --start-minimized")
    hl.exec_cmd("command -v Apploggd && Apploggd --startup")
    hl.exec_cmd("command -v steam && steam -silent")
end)
