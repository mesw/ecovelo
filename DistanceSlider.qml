import QtQuick
import QtQuick.Controls

/*!
    \qmltype DistanceSlider
    \brief A labeled slider for selecting a distance value with a unit suffix.

    Properties:
    - minimumValue / maximumValue: slider range
    - stepSize: increment
    - value: current value
    - unit: display suffix (default "km")
    - label: text below the slider (default "Distance")
*/
Item {
    id: root

    property real minimumValue: 0
    property real maximumValue: 100
    property real stepSize: 1
    property alias value: slider.value
    property string unit: "km"
    property string label: "Distance"

    Rectangle {
        anchors.fill: parent
        color: "#1a1a2e"
        border.color: "#555"
        border.width: 2
        radius: 6

        Column {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Math.round(slider.value) + root.unit
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            Slider {
                id: slider
                width: parent.width
                from: root.minimumValue
                to: root.maximumValue
                stepSize: root.stepSize
                value: root.minimumValue
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.label
                color: "white"
                font.pixelSize: 14
            }
        }
    }
}
