import QtQuick
import QtQuick.Controls

Item {
    id: root

    property int selectedIndex: -1
    property var vehicles: []

    signal vehicleSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: "#1a1a2e"
        border.color: "#555"
        border.width: 2
        radius: 6

        Row {
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: root.vehicles.length

                Rectangle {
                    required property int index
                    width: (root.width - 24 - (root.vehicles.length - 1) * 6) / root.vehicles.length
                    height: 36
                    color: root.selectedIndex === index ? "#3a1a1a" : "#2a2a3e"
                    border.color: root.selectedIndex === index ? "#ff4040" : "#444"
                    border.width: root.selectedIndex === index ? 2 : 1
                    radius: 4

                    Text {
                        anchors.centerIn: parent
                        text: root.vehicles[index].name
                        color: root.selectedIndex === index ? "#ff8080" : "#aaaaaa"
                        font.pixelSize: 12
                        font.bold: root.selectedIndex === index
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.vehicleSelected(root.selectedIndex === index ? -1 : index)
                    }
                }
            }
        }
    }
}
