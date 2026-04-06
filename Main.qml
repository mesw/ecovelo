import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    width: 420
    height: 520
    visible: true
    title: "Speed Dial Demo"
    color: "grey"


    Rectangle {

        anchors.fill: parent
        anchors.margins: (parent.height+parent.width)/20


    SpeedDial {
        id: speedDial
        width: parent.width > parent.height ? parent.height : parent.width
        height: width
        anchors.horizontalCenter: parent.horizontalCenter
        minimumValue: 10
        maximumValue: 180
        stepSize: 20
        value: 80
    }
}


        DistanceSlider {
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

