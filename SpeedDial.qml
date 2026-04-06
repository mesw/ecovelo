import QtQuick
import QtQuick.Controls

/*!
    \qmltype SpeedDial
    \brief A circular speedometer-style dial for selecting a numeric value.

    Properties:
    - minimumValue: lower bound (default 0)
    - maximumValue: upper bound (default 280)
    - stepSize: increment between tick marks (default 20)
    - value: current selected value
    - tickFontSize: font size for tick labels (default 16)
    - needleColor: fill color of the needle (default "white")
    - needleBorderColor: border color of the needle (default "black")
*/
Item {
    id: root

    property real minimumValue: 0
    property real maximumValue: 280
    property real stepSize: 20
    property alias value: dial.value
    property int tickFontSize: 16
    property color needleColor: "white"
    property color needleBorderColor: "black"

    // How many tick marks we need
    readonly property int tickCount: Math.round((maximumValue - minimumValue) / stepSize) + 1

    Dial {
        id: dial
        anchors.fill: parent

        from: root.minimumValue
        to: root.maximumValue
        stepSize: root.stepSize
        value: root.minimumValue

        background: Rectangle {
            x: dial.leftPadding
            y: dial.topPadding
            width: dial.availableWidth
            height: dial.availableHeight
            color: "transparent"
            radius: width / 2
            border.color: "black"
            border.width: 2

            Repeater {
                model: root.tickCount

                Item {
                    width: parent.width
                    height: parent.height

                    property real tickValue: root.minimumValue + index * root.stepSize
                    property real startAngle: -140
                    property real angleRange: 280
                    property real currentAngle: startAngle + (index * (angleRange / (root.tickCount - 1)))

                    rotation: currentAngle

                    Rectangle {
                        anchors.top: parent.top
                        anchors.topMargin: 15
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 2
                        height: 10
                        color: "black"
                    }

                    Text {
                        anchors.top: parent.top
                        anchors.topMargin: 30
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Math.round(tickValue).toString()
                        font.pixelSize: root.tickFontSize
                        rotation: -parent.currentAngle
                    }
                }
            }
        }

        handle: Item {
            x: dial.background.x + dial.background.width / 2 - width / 2
            y: dial.background.y + dial.background.height / 2 - height / 2
            width: 20
            height: dial.background.height / 2 + 30

            rotation: dial.angle

            Rectangle {
                anchors.bottom: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                width: 12
                height: dial.background.height / 2 - 10
                color: root.needleColor
                border.color: root.needleBorderColor
                border.width: 2
                radius: 3
            }

            Rectangle {
                anchors.centerIn: parent
                width: 30
                height: 30
                color: root.needleColor
                border.color: root.needleBorderColor
                border.width: 2
                radius: 15
            }
        }
    }
}
