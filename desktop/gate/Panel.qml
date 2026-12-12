// GAP OS compositor gate — layer-shell top panel.
//
// This is a test fixture, not the GAP Shell. It proves that KWin can host a
// LayerShellQt surface, reserve screen space, and render a Qt Quick scene.
import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

Window {
    id: panel
    visible: true
    width: 1280
    height: 40
    color: "#0B1020"

    LayerShell.Window.anchors: LayerShell.Window.AnchorTop
                                 | LayerShell.Window.AnchorLeft
                                 | LayerShell.Window.AnchorRight
    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.exclusionZone: 40
    LayerShell.Window.scope: "gap-gate-panel"
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 16
        height: parent.height
        spacing: 12

        Text {
            text: "GAP"
            color: "#7FE3D4"
            font.pixelSize: 18
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
        }
        Text {
            text: "Compositor Gate"
            color: "#E6EAF2"
            font.pixelSize: 14
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        text: "layer-shell panel"
        color: "#9AA6BF"
        font.pixelSize: 13
    }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 2
        color: "#2BD9C0"
        opacity: 0.7
    }
}
