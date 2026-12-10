import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: win

    property bool open: false
    property real progress: open ? 1 : 0
    property var counts: ({})

    readonly property int panelWidth: Math.round(width / 4)
    readonly property int edge: 0

    visible: open || progress > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "launcher"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Behavior on progress {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutQuint
        }
    }

    onOpenChanged: {
        if (open) {
            input.text = "";
            list.currentIndex = 0;
            input.forceActiveFocus();
        }
    }

    function launch(entry) {
        const next = Object.assign({}, counts);
        next[entry.id] = (next[entry.id] || 0) + 1;
        counts = next;
        store.setText(JSON.stringify(next));
        entry.execute();
        open = false;
    }

    FileView {
        id: store
        path: Quickshell.env("HOME") + "/.cache/blueprint-launcher.json"
        printErrors: false
        onLoaded: {
            try {
                win.counts = JSON.parse(text());
            } catch (e) {
                win.counts = {};
            }
        }
        onLoadFailed: win.counts = {}
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            win.open = !win.open;
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: win.open = false
    }

    Rectangle {
        x: parent.width - (win.panelWidth + win.edge) * win.progress
        y: win.edge
        width: win.panelWidth
        height: parent.height - win.edge * 2
        radius: 0
        color: "#0a0a0a"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.14)

        MouseArea {
            anchors.fill: parent
        }

        TextInput {
            id: input
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                leftMargin: 24
                rightMargin: 24
            }
            height: 56
            verticalAlignment: TextInput.AlignVCenter
            color: "#ededed"
            clip: true
            font.family: "JetBrains Mono"
            font.pixelSize: 15
            font.letterSpacing: 2

            onTextChanged: list.currentIndex = 0
            Keys.onEscapePressed: win.open = false
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onReturnPressed: if (list.currentItem) win.launch(list.currentItem.entry)

            Text {
                visible: input.text === ""
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
                color: "#ffffff"
                font: input.font
            }
        }

        Rectangle {
            id: divider
            anchors {
                top: input.bottom
                left: parent.left
                right: parent.right
            }
            height: 1
            color: Qt.rgba(1, 1, 1, 0.14)
        }

        ListView {
            id: list
            anchors {
                top: divider.bottom
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: 12
            }
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds

            model: ScriptModel {
                values: {
                    const q = input.text.trim().toLowerCase();
                    return Array.from(DesktopEntries.applications.values)
                        .filter(e => !e.noDisplay && e.name.toLowerCase().includes(q))
                        .sort((a, b) => {
                            const as = a.name.toLowerCase().startsWith(q);
                            const bs = b.name.toLowerCase().startsWith(q);
                            if (as !== bs) return as ? -1 : 1;
                            const ca = win.counts[a.id] || 0;
                            const cb = win.counts[b.id] || 0;
                            if (ca !== cb) return cb - ca;
                            return a.name.localeCompare(b.name);
                        });
                }
            }

            delegate: Rectangle {
                id: row

                required property var modelData
                required property int index
                readonly property var entry: modelData

                width: ListView.view.width
                height: 40
                radius: 0
                color: ListView.isCurrentItem ? Qt.rgba(1, 1, 1, 0.07) : "transparent"

                Text {
                    anchors {
                        left: parent.left
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: 12
                        rightMargin: 12
                    }
                    elide: Text.ElideRight
                    text: row.entry.name.toLowerCase()
                    color: row.ListView.isCurrentItem ? "#ededed" : "#7e7e7e"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 13
                    font.letterSpacing: 2
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: list.currentIndex = row.index
                    onClicked: win.launch(row.entry)
                }
            }
        }
    }
}
