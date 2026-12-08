import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property color col_bg: "#1a1b26"
    property color col_fg: "#a9b1d6"
    property color col_muted: "#444b6a"
    property color col_cyan: "#0db9d7"
    property color col_red: "#f7768e"
    property string fontFamily: "JetBrainsMono Nerd Font"

    readonly property int defaultTimeout: 5000

    function iconSource(n) {
        if (n.image)
            return n.image;
        if (!n.appIcon)
            return "";
        if (n.appIcon.startsWith("/"))
            return "file://" + n.appIcon;
        if (n.appIcon.includes("://"))
            return n.appIcon;
        return Quickshell.iconPath(n.appIcon, true);
    }

    NotificationServer {
        id: server
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true

        onNotification: n => n.tracked = true
    }

    screen: Quickshell.screens.find(s => s.name === "DP-3") ?? Quickshell.screens[0]
    visible: server.trackedNotifications.values.length > 0
    anchors.top: true
    anchors.right: true
    margins.top: 8
    margins.right: 8
    implicitWidth: 380
    implicitHeight: stack.implicitHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "notifications"

    ColumnLayout {
        id: stack
        width: parent.width
        spacing: 8

        Repeater {
            model: server.trackedNotifications

            Rectangle {
                id: card
                required property Notification modelData
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                readonly property var defaultAction: modelData.actions.find(a => a.identifier === "default")
                readonly property var buttons: modelData.actions.filter(a => a.identifier !== "default")

                Layout.fillWidth: true
                implicitHeight: content.implicitHeight + 20
                color: root.col_bg
                border.color: critical ? root.col_red : (hover.hovered ? root.col_cyan : root.col_muted)
                border.width: 1
                radius: 8

                Timer {
                    interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout * 1000 : root.defaultTimeout
                    running: !hover.hovered && !(card.critical && card.modelData.expireTimeout <= 0)
                    onTriggered: card.modelData.expire()
                }

                HoverHandler {
                    id: hover
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: event => {
                        if (event.button === Qt.LeftButton && card.defaultAction)
                            card.defaultAction.invoke();
                        else
                            card.modelData.dismiss();
                    }
                }

                RowLayout {
                    id: content
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 10
                    }
                    spacing: 10

                    IconImage {
                        Layout.alignment: Qt.AlignTop
                        visible: source != ""
                        implicitSize: 40
                        source: root.iconSource(card.modelData)
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                Layout.fillWidth: true
                                text: card.modelData.appName
                                visible: text !== ""
                                elide: Text.ElideRight
                                color: root.col_muted
                                font {
                                    family: root.fontFamily
                                    pixelSize: 11
                                }
                            }

                            Text {
                                text: "\uf00d"
                                color: closeMouse.containsMouse ? root.col_red : root.col_muted
                                font {
                                    family: root.fontFamily
                                    pixelSize: 12
                                }

                                MouseArea {
                                    id: closeMouse
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    onClicked: card.modelData.dismiss()
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: card.modelData.summary
                            visible: text !== ""
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            color: root.col_fg
                            font {
                                family: root.fontFamily
                                pixelSize: 14
                                bold: true
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: card.modelData.body
                            visible: text !== ""
                            wrapMode: Text.Wrap
                            maximumLineCount: 5
                            elide: Text.ElideRight
                            textFormat: Text.StyledText
                            color: root.col_fg
                            linkColor: root.col_cyan
                            font {
                                family: root.fontFamily
                                pixelSize: 13
                            }
                            onLinkActivated: link => Qt.openUrlExternally(link)
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            visible: card.buttons.length > 0
                            spacing: 6

                            Repeater {
                                model: card.buttons

                                Rectangle {
                                    id: button
                                    required property NotificationAction modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 26
                                    radius: 4
                                    color: buttonMouse.containsMouse ? root.col_muted : "transparent"
                                    border.color: root.col_muted
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        width: parent.width - 12
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        text: button.modelData.text
                                        color: root.col_fg
                                        font {
                                            family: root.fontFamily
                                            pixelSize: 12
                                        }
                                    }

                                    MouseArea {
                                        id: buttonMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: button.modelData.invoke()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
