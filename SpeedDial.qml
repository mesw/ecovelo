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

    // Fuel consumption coefficients: FC(v) = fuelAlpha/v + fuelBeta + fuelGamma*v^2  [L/100km]
    property real fuelAlpha: 0
    property real fuelBeta: 0
    property real fuelGamma: 0
    readonly property bool hasFuel: fuelAlpha > 0 || fuelBeta > 0 || fuelGamma > 0

    readonly property int tickCount: Math.round((maximumValue - minimumValue) / stepSize) + 1

    // The five speed multipliers for the duration ring
    readonly property var durationFactors: [0.50, 0.75, 1.0, 1.25, 1.50]

    function fuelRate(speed) {
        if (speed <= 0) return 0
        return fuelAlpha / speed + fuelBeta + fuelGamma * speed * speed
    }

    function formatFuel(speed) {
        if (!hasFuel || speed <= 0) return ""
        var rate = fuelRate(speed)
        if (!isFinite(rate) || rate <= 0) return ""
        return rate.toFixed(1) + "L/100"
    }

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
        color: "#0d0d14"
        radius: width / 2
        border.color: "#555"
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
            width: Math.max(durationText.implicitWidth, fuelText.implicitWidth)
            height: durationText.implicitHeight + (root.hasFuel ? fuelText.implicitHeight + 2 : 0)

            Text {
                id: durationText
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.formatDuration(durationMinutes)
                font.pixelSize: 13
                font.bold: index === 2
                color: "white"
            }

            Text {
                id: fuelText
                anchors.top: durationText.bottom
                anchors.topMargin: 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.formatFuel(factorSpeed)
                font.pixelSize: 10
                color: index === 2 ? "#ff8080" : "#888888"
                visible: root.hasFuel
            }
        }
    }

    // --- Tick marks on outer ring for each duration ---
    Repeater {
        model: root.showDurationRing && dial.value > 0 ? root.durationFactors.length : 0

        Rectangle {
            property real factorSpeed: dial.value * root.durationFactors[index]
            property bool inRange: factorSpeed >= root.minimumValue && factorSpeed <= root.maximumValue
            property real tickAngle: root.angleForSpeed(factorSpeed)
            property real angleRad: (tickAngle - 90) * Math.PI / 180
            property real tickRadius: root.width / 2 - 8

            visible: inRange
            width: 2
            height: 12
            color: index === 2 ? "#ff4040" : "white"
            x: root.width / 2 + tickRadius * Math.cos(angleRad) - width / 2
            y: root.height / 2 + tickRadius * Math.sin(angleRad) - height / 2
            rotation: tickAngle
            transformOrigin: Item.Center
        }
    }

    // --- The Dial itself (inner circle with speed ticks) ---
    Dial {
        id: dial
        anchors.centerIn: parent
        width: parent.width * 0.77
        height: parent.height * 0.77

        from: root.minimumValue
        to: root.maximumValue
        stepSize: root.stepSize
        value: root.minimumValue

        background: Rectangle {
            x: dial.leftPadding
            y: dial.topPadding
            width: dial.availableWidth
            height: dial.availableHeight
            color: "#111827"
            radius: width / 2
            border.color: "#445"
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

                    Text {
                        anchors.top: parent.top
                        anchors.topMargin: 5
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Math.round(tickValue).toString()
                        font.pixelSize: root.tickFontSize
                        rotation: -parent.currentAngle
                        color: "white"
                        font.bold: true
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.topMargin: 28
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 2
                        height: 10
                        color: "white"
                    }
                }
            }
        }

        handle: Item {
            x: dial.background.x + dial.background.width / 2 - width / 2
            y: dial.background.y + dial.background.height / 2 - height / 2
            width: 40
            height: dial.background.height*0.9

            rotation: dial.angle

            Canvas {
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)

                    var cx = width / 2
                    var cy = height / 2
                    var tipY = 6
                    var counterY = cy + 18

                    // Needle side gradient (left-to-right highlight)
                    var grad = ctx.createLinearGradient(cx - 10, 0, cx + 10, 0)
                    grad.addColorStop(0,   "#8B0000")
                    grad.addColorStop(0.5, "#ff4040")
                    grad.addColorStop(1,   "#8B0000")

                    // Tapered needle body with quadratic curves for smooth sides
                    ctx.beginPath()
                    ctx.moveTo(cx, tipY)
                    ctx.quadraticCurveTo(cx - 9, cy - 5, cx - 9, cy)
                    ctx.lineTo(cx - 4, counterY)
                    ctx.lineTo(cx, counterY + 4)
                    ctx.lineTo(cx + 4, counterY)
                    ctx.lineTo(cx + 9, cy)
                    ctx.quadraticCurveTo(cx + 9, cy - 5, cx, tipY)
                    ctx.closePath()
                    ctx.fillStyle = grad
                    ctx.fill()
                    ctx.strokeStyle = "#300"
                    ctx.lineWidth = 1
                    ctx.stroke()

                    // Hub circle with radial gradient
                    var hubGrad = ctx.createRadialGradient(cx - 3, cy - 3, 2, cx, cy, 16)
                    hubGrad.addColorStop(0, "#ff6060")
                    hubGrad.addColorStop(1, "#5a0000")
                    ctx.beginPath()
                    ctx.arc(cx, cy, 16, 0, Math.PI * 2)
                    ctx.fillStyle = hubGrad
                    ctx.fill()
                    ctx.strokeStyle = "#200"
                    ctx.lineWidth = 2
                    ctx.stroke()
                }
            }
        }
    }
}
