import QtQuick
import QtQuick.Controls

Window {
    width: 460
    height: 560
    visible: true
    title: "Speed Dial Demo"
    color: "#0d0d14"

    readonly property bool isMobile: Screen.width / Screen.devicePixelRatio < 600
    property bool settingsVisible: false
    property real maxSpeed: 210

    onMaxSpeedChanged: {
        if (speedDial.value > maxSpeed)
            speedDial.value = maxSpeed
    }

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
            maximumValue: maxSpeed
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

    Rectangle {
        id: settingsButton
        width: 36
        height: 36
        radius: 18
        color: settingsVisible ? "#334455" : "transparent"
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 10
        z: 10

        Text {
            anchors.centerIn: parent
            text: "⚙"
            font.pixelSize: 20
            color: "white"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: settingsVisible = !settingsVisible
        }
    }

    Rectangle {
        id: settingsPanel
        visible: settingsVisible
        width: 240
        height: 90
        radius: 12
        color: "#1a1a2e"
        border.color: "#445"
        border.width: 1
        anchors.top: settingsButton.bottom
        anchors.right: settingsButton.right
        anchors.topMargin: 6
        z: 10

        Column {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            Row {
                spacing: 8
                Text { text: "Max Speed"; color: "white"; font.pixelSize: 13 }
                Text { text: maxSpeed + " km/h"; color: "#ff4040"; font.pixelSize: 13; font.bold: true }
            }

            Slider {
                width: parent.width
                from: 50
                to: 300
                stepSize: 10
                value: maxSpeed
                onMoved: maxSpeed = value

                background: Rectangle {
                    x: parent.leftPadding
                    y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    width: parent.availableWidth
                    height: 4
                    radius: 2
                    color: "#445"

                    Rectangle {
                        width: parent.parent.visualPosition * parent.width
                        height: parent.height
                        radius: parent.radius
                        color: "#ff4040"
                    }
                }

                handle: Rectangle {
                    x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                    y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    width: 16
                    height: 16
                    radius: 8
                    color: parent.pressed ? "#cc3333" : "#ff4040"
                }
            }
        }
    }
}
