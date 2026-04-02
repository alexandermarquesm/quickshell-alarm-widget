import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import qs.services
import qs.modules.common
import qs.modules.common.widgets

Item {
    id: root
    anchors.fill: parent

    // State
    property int secondsLeft: 0
    property bool isRunning: false
    property bool isAlarming: false
    property bool isContinuous: continuousSwitch.checked

    function formatTime(total) {
        let m = Math.floor(total / 60);
        let s = Math.floor(total % 60);
        let ms = m < 10 ? "0" + m : m;
        let ss = s < 10 ? "0" + s : s;
        return ms + ":" + ss;
    }

    // Logic
    Timer {
        id: countdownTimer
        interval: 1000
        repeat: true
        running: root.isRunning && root.secondsLeft > 0
        onTriggered: {
            root.secondsLeft -= 1
            if (root.secondsLeft === 0) {
                root.startAlarm()
            }
        }
    }

    Timer {
        id: alarmSoundTimer
        interval: 2000
        repeat: true
        running: root.isAlarming && root.isContinuous
        triggeredOnStart: true
        onTriggered: root.playAlarmSound()
    }

    function toggleTimer() {
        if (root.isAlarming) {
            root.stopAlarm()
        } else if (root.isRunning) {
            root.isRunning = false
            root.secondsLeft = 0
        } else {
            let total = (minBox.value * 60) + secBox.value
            if (total > 0) {
                root.secondsLeft = total
                root.isRunning = true
            }
        }
    }

    function startAlarm() {
        root.isRunning = false
        if (root.isContinuous) {
            root.isAlarming = true
        } else {
            root.isAlarming = false
            root.playAlarmSound()
            root.secondsLeft = 0
        }
    }

    function stopAlarm() {
        root.isAlarming = false
        root.isRunning = false
        root.secondsLeft = 0
    }

    function playAlarmSound() {
        Quickshell.execDetached(["canberra-gtk-play", "--id", "message-new-instant"])
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // 1. Header
        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            spacing: 12
            MaterialSymbol {
                text: "alarm"
                iconSize: 22
                color: Appearance.colors.colPrimary
            }
            StyledText {
                text: Translation.tr("Alarm")
                font.pixelSize: Appearance.font.pixelSize.large
                color: Appearance.colors.colOnLayer1
            }
            Item { Layout.fillWidth: true }
        }

        // Separator
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Appearance.colors.colOutlineVariant
            opacity: 0.3
        }

        // 2. Main content area
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 20
                width: parent.width

                // Time Selection (Visible when not active)
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    visible: !root.isRunning && !root.isAlarming
                    spacing: 20

                    ColumnLayout {
                        spacing: 6
                        StyledText { text: Translation.tr("min"); font.pixelSize: 14; Layout.alignment: Qt.AlignHCenter; opacity: 0.6 }
                        StyledSpinBox { 
                            id: minBox
                            from: 0; to: 59; value: 5
                            implicitWidth: 130
                            baseHeight: 55
                        }
                    }

                    StyledText { 
                        text: ":"
                        font.pixelSize: 40
                        color: Appearance.colors.colOnLayer1
                        opacity: 0.8
                        Layout.bottomMargin: -25
                    }

                    ColumnLayout {
                        spacing: 6
                        StyledText { text: Translation.tr("sec"); font.pixelSize: 14; Layout.alignment: Qt.AlignHCenter; opacity: 0.6 }
                        StyledSpinBox { 
                            id: secBox
                            from: 0; to: 59; value: 0
                            implicitWidth: 130
                            baseHeight: 55
                        }
                    }
                }

                // Countdown Display
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    visible: root.isRunning || root.isAlarming
                    text: root.formatTime(root.secondsLeft)
                    font.pixelSize: 72
                    color: root.isAlarming ? Appearance.colors.colError : Appearance.colors.colOnLayer1
                }
            }
        }

        // Separator
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Appearance.colors.colOutlineVariant
            opacity: 0.3
        }

        // 3. Footer / Controls
        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            spacing: 16

            // Action Button
            RippleButton {
                id: actionButton
                Layout.fillWidth: true
                implicitHeight: 55
                
                colBackground: root.isAlarming ? Appearance.colors.colErrorContainer : (root.isRunning ? Appearance.colors.colSecondaryContainer : Appearance.colors.colPrimary)
                colBackgroundHover: root.isAlarming ? Appearance.colors.colErrorContainerHover : (root.isRunning ? Appearance.colors.colSecondaryContainerHover : Appearance.colors.colPrimaryHover)
                
                onClicked: root.toggleTimer()

                contentItem: Item {
                    StyledText {
                        anchors.centerIn: parent
                        text: root.isAlarming ? Translation.tr("STOP!") : (root.isRunning ? Translation.tr("Stop") : Translation.tr("Start"))
                        color: root.isAlarming ? Appearance.colors.colOnErrorContainer : (root.isRunning ? Appearance.colors.colOnSecondaryContainer : Appearance.colors.colOnPrimary)
                        font.pixelSize: Appearance.font.pixelSize.larger
                        font.bold: true
                    }
                }
            }

            // Continuous Toggle
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                StyledText { 
                    text: Translation.tr("Repeat alarm sound")
                    font.pixelSize: Appearance.font.pixelSize.small
                    color: Appearance.colors.colOnLayer1
                    opacity: 0.7
                    Layout.fillWidth: true
                }
                StyledSwitch { id: continuousSwitch; checked: true }
            }
        }
    }
}
