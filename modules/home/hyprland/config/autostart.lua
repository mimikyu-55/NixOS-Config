-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
    hl.exec_cmd("protonvpn-app")
    hl.exec_cmd("discord --start-minimized")
    hl.exec_cmd("Apploggd --startup")
    hl.exec_cmd("steam -silent")
    hl.exec_cmd("gsr-ui launch-daemon")
end)
