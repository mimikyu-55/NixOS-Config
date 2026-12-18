-------------------
---- AUTOSTART ----
-------------------

local startupPopups = { workspace = "special:startup silent" }

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("qs")
    hl.exec_cmd("protonvpn-app")
    hl.exec_cmd("discord --start-minimized")
    hl.exec_cmd("Apploggd --startup")
    hl.exec_cmd("steam -silent")
    hl.exec_cmd("qbittorrent")
end)
