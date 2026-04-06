import QtQuick
import QtQuick.Controls

Window {
    width: 460
    height: 560
    visible: true
    title: "Speed Dial Demo"
    color: "#0d0d14"

    readonly property bool isMobile: Screen.width / Screen.devicePixelRatio < 600

    Rectangle {
        anchors.fill: parent
        anchors.margins: isMobile ? 0 : (parent.height+parent.width)/20
        color: "transparent"

        SpeedDial {
            id: speedDial
            width: parent.width > parent.height ? parent.height : parent.width
            height: width
            anchors.horizontalCenter: parent.horizontalCenter
            minimumValue: 10
            maximumValue: 210
            stepSize: isMobile ? 20 : 10
            value: 80
            distance: distanceSlider.value
        }
    }
    DistanceSlider {
        id: distanceSlider
        width: 260
        height: 80
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        minimumValue: 0
        maximumValue: 100
        stepSize: 1
        unit: "km"
        label: "Distance"
        value: 20
    }
}
