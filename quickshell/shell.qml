import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    property real mx: 0
    property real my: 0
    property real sx: 0
    property real sy: 0
    property bool seeded: false

    Process {
        running: true
        command: ["sh", "-c", "while :; do hyprctl cursorpos; sleep 0.016; done"]
        stdout: SplitParser {
            onRead: line => {
                const p = line.split(",");
                root.mx = +p[0];
                root.my = +p[1];
                if (!root.seeded) {
                    root.sx = root.mx;
                    root.sy = root.my;
                    root.seeded = true;
                }
            }
        }
    }

    FrameAnimation {
        running: Math.abs(root.mx - root.sx) + Math.abs(root.my - root.sy) > 0.01
        onTriggered: {
            const k = 1 - Math.exp(-frameTime * 12);
            root.sx += (root.mx - root.sx) * k;
            root.sy += (root.my - root.sy) * k;
        }
    }

    Launcher {}

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property var modelData

            readonly property bool inside: root.mx >= screen.x && root.mx < screen.x + screen.width
                && root.my >= screen.y && root.my < screen.y + screen.height

            screen: modelData
            color: "black"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "blueprint"
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            ShaderEffect {
                anchors.fill: parent

                property vector2d size: Qt.vector2d(width, height)
                property vector2d cursor: Qt.vector2d(root.sx - win.screen.x, root.sy - win.screen.y)
                property real hover: win.inside ? 1 : 0

                fragmentShader: Qt.resolvedUrl("grid.frag.qsb")
            }

            Text {
                visible: win.inside
                anchors.right: parent.right
                anchors.rightMargin: 40
                anchors.top: parent.top
                anchors.topMargin: 73
                color: "#7e7e7e"
                font.family: "monospace"
                font.pixelSize: 15
                font.weight: Font.Medium
                font.letterSpacing: 8
                text: "X " + ((root.mx - win.screen.x) * 0.2646).toFixed(1)
                    + " \u00b7 Y " + ((root.my - win.screen.y) * 0.2646).toFixed(1) + " MM"
            }
        }
    }
}
