// GAP OS compositor gate — normal xdg-shell client.
//
// Proves that a regular Qt 6 Wayland window maps, renders, and can be
// managed by KWin alongside the layer-shell panel.
import QtQuick
import QtQuick.Window

Window {
    id: root
    visible: true
    width: 560
    height: 340
    title: "GAP Gate Test Window"
    color: "#101828"

    Rectangle {
        id: content
        anchors.fill: parent
        color: "#101828"
        border.color: "#2A3550"
        border.width: 1
        focus: true

        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_K) {
                console.log("GAP_INPUT_KEYBOARD K")
                event.accepted = true
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: function(mouse) {
                content.forceActiveFocus()
                console.log("GAP_INPUT_MOUSE " + mouse.x + "," + mouse.y)
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 10

            Text {
                text: "GAP COMPOSITOR GATE"
                color: "#7FE3D4"
                font.pixelSize: 22
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Text {
                text: "Qt 6 · Wayland · xdg-shell"
                color: "#9AA6BF"
                font.pixelSize: 14
                anchors.horizontalCenter: parent.horizontalCenter
            }
            Rectangle {
                width: 220
                height: 4
                radius: 2
                color: "#2BD9C0"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
