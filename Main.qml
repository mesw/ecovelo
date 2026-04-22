import QtQuick
import QtQuick.Controls

Window {
    id: root
    width: 460
    height: 640
    visible: true
    title: "Eco Velo"
    color: "#0d0d14"

    readonly property bool isMobile: Screen.width / Screen.devicePixelRatio < 600

    // FC(v) = alpha/v + beta + gamma*v^2  [L/100km], COPERT-inspired coefficients
    readonly property var vehicles: [
        { name: "Small",  alpha: 170, beta: 0.40, gamma: 0.000280 },
        { name: "Medium", alpha: 215, beta: 0.50, gamma: 0.000362 },
        { name: "Large",  alpha: 250, beta: 0.70, gamma: 0.000480 },
        { name: "SUV",    alpha: 240, beta: 0.80, gamma: 0.000540 },
        { name: "Diesel", alpha: 160, beta: 0.38, gamma: 0.000280 },
    ]

    property int selectedVehicle: -1

    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            bottom: vehicleSelector.top
            topMargin: isMobile ? 0 : (root.height + root.width) / 20
            leftMargin: isMobile ? 0 : (root.height + root.width) / 20
            rightMargin: isMobile ? 0 : (root.height + root.width) / 20
        }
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
            fuelAlpha: selectedVehicle >= 0 ? vehicles[selectedVehicle].alpha : 0
            fuelBeta:  selectedVehicle >= 0 ? vehicles[selectedVehicle].beta  : 0
            fuelGamma: selectedVehicle >= 0 ? vehicles[selectedVehicle].gamma : 0
        }
    }

    VehicleSelector {
        id: vehicleSelector
        width: 260
        height: 50
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: distanceSlider.top
        anchors.bottomMargin: 8
        vehicles: root.vehicles
        selectedIndex: root.selectedVehicle
        onVehicleSelected: (index) => root.selectedVehicle = index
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
