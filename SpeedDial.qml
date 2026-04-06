import QtQuick
import QtQuick.Controls

/*!
    \qmltype SpeedDial
    \brief A circular speedometer-style dial with an outer duration ring.

    The outer ring displays travel durations for the current speed and
    neighboring speeds at +/-25% and +/-50%, computed from the \c distance property.

    Properties:
    - minimumValue / maximumValue: selectable speed range
    - stepSize: increment between tick marks
    - value: current selected speed
    - distance: travel distance used to compute durations
    - showDurationRing: whether to show the outer duration ring (default true)
*/
Item {
    id: root

    property real minimumValue: 0
    property real maximumValue: 280
    property real stepSize: 20
    property alias value: dial.value
    property real distance: 20

    property int tickFontSize: 16
    property color needleColor: "red"
    property color needleBorderColor: "black"
    property bool showDurationRing: true

    readonly property int tickCount: Math.round((maximumValue - minimumValue) / stepSize) + 1

    // The five speed multipliers for the duration ring
    readonly property var durationFactors: [0.50, 0.75, 1.0, 1.25, 1.50]

    function formatDuration(minutes) {
        if (!isFinite(minutes) || minutes <= 0)
            return "\u2014";
        if (minutes < 1)
            return Math.round(minutes * 60) + "s";
        if (minutes < 60)
            return Math.round(minutes) + "min";
        var h = Math.floor(minutes / 60);
        var m = Math.round(minutes % 60);
        return m > 0 ? h + "h" + m + "min" : h + "h";
    }

    function angleForSpeed(speed) {
        var fraction = (speed - minimumValue) / (maximumValue - minimumValue);
        fraction = Math.max(0, Math.min(1, fraction));
        return -140 + fraction * 280;
    }

    // --- Outer decorative circle ---
    Rectangle {
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        color: "transparent"
        radius: width / 2
        border.color: "black"
        border.width: 2
    }

    // --- Duration labels on the outer ring ---
    Repeater {
        model: root.showDurationRing && dial.value > 0 ? root.durationFactors.length : 0

        Item {
            id: durationItem

            property real factorSpeed: dial.value * root.durationFactors[index]
            property real durationMinutes: factorSpeed > 0 ? (root.distance / factorSpeed) * 60 : 0
            property real labelAngle: root.angleForSpeed(factorSpeed)
            property bool inRange: factorSpeed >= root.minimumValue && factorSpeed <= root.maximumValue

            visible: inRange

            property real centerX: root.width / 2
            property real centerY: root.height / 2
            property real ringRadius: root.width * 0.45
            property real angleRad: (labelAngle - 90) * Math.PI / 180

            x: centerX + ringRadius * Math.cos(angleRad) - width / 2
            y: centerY + ringRadius * Math.sin(angleRad) - height / 2
            width: durationText.implicitWidth
            height: durationText.implicitHeight

            Text {
                id: durationText
                anchors.centerIn: parent
                text: root.formatDuration(durationMinutes)
                font.pixelSize: 13
                font.bold: index === 2
                color: "#8B0000"
            }
        }
    }

    // --- The Dial itself (inner circle with speed ticks) ---
    Dial {
        id: dial
        anchors.centerIn: parent
        width: parent.width * 0.75
        height: parent.height * 0.75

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
