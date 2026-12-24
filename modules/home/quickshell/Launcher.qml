import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls

PanelWindow {
    id: launcher
    visible: false
    color: "transparent"
    implicitWidth: 500
    implicitHeight: 400
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "launcher"

    property color col_bg: "#1a1b26"
    property color col_fg: "#a9b1d6"
    property color col_muted: "#444b6a"
    property string fontFamily: "JetBrainsMono Nerd Font"

    property var apps: DesktopEntries.applications.values
        .filter(a => !a.noDisplay && a.name.toLowerCase().includes(search.text.toLowerCase()))
        .sort((a, b) => a.name.localeCompare(b.name))

    function toggle() {
        visible = !visible;
        if (visible) {
            search.text = "";
            list.currentIndex = 0;
            search.forceActiveFocus();
        }
    }

    // execute() ignores Terminal=true, so terminal apps would start with no window
    function launch(entry) {
        if (entry.runInTerminal)
            Quickshell.execDetached({
                command: ["ghostty", "-e", ...entry.command],
                workingDirectory: entry.workingDirectory
            });
        else
            entry.execute();
        visible = false;
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            launcher.toggle();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: launcher.col_bg
        border.color: launcher.col_muted
        border.width: 1
        radius: 8

        TextField {
            id: search
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 10
            }
            color: launcher.col_fg
            placeholderText: "Search…"
            placeholderTextColor: launcher.col_muted
            font {
                family: launcher.fontFamily
                pixelSize: 16
            }
            background: Rectangle {
                color: "transparent"
            }

            onTextChanged: list.currentIndex = 0
            Keys.onEscapePressed: launcher.visible = false
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onReturnPressed: {
                if (launcher.apps.length)
                    launcher.launch(launcher.apps[list.currentIndex]);
            }
        }

        ListView {
            id: list
            anchors {
                top: search.bottom
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: 10
            }
            clip: true
            model: launcher.apps

            delegate: Rectangle {
                id: entry
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 32
                radius: 4
                color: ListView.isCurrentItem ? launcher.col_muted : "transparent"

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    spacing: 10

                    IconImage {
                        implicitSize: 20
                        source: Quickshell.iconPath(entry.modelData.icon, true)
                    }

                    Text {
                        text: entry.modelData.name
                        color: launcher.col_fg
                        font {
                            family: launcher.fontFamily
                            pixelSize: 14
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: list.currentIndex = entry.index
                    onClicked: launcher.launch(entry.modelData)
                }
            }
        }
    }
}
