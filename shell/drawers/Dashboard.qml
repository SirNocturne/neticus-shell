import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.components

Item {
    id: root

    property bool active: false

    focus: active
    onActiveChanged: if (active)
        Qt.callLater(() => {
            if (root.active)
                root.forceActiveFocus();
        })
    Keys.onEscapePressed: Drawers.close()

    implicitHeight: layout.implicitHeight + 22 + 24

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.leftMargin: Tokens.drawerPadding
        anchors.rightMargin: Tokens.drawerPadding
        anchors.topMargin: Tokens.drawerPadding
        anchors.bottomMargin: 24
        spacing: 16

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: false
            Layout.preferredHeight: 232
            spacing: 26

            ColumnLayout {
                Layout.preferredWidth: 220
                Layout.fillHeight: true
                spacing: 4

                Label {
                    text: Tokens.motto
                    font.italic: true
                }
            }
        }
    }
}
