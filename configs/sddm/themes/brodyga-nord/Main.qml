import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window
import Qt5Compat.GraphicalEffects

Rectangle {
    id: root

    width: Screen.width > 0 ? Screen.width : 1920
    height: Screen.height > 0 ? Screen.height : 1080
    color: root.bgColor

    // ---------------------------------------------------------------- theme
    // theme.conf holds the default Nord palette; theme.conf.user is written by
    // ~/.config/sddm/theme.sh and overrides these values for the active theme.
    readonly property color bgColor: config.bgColor ? config.bgColor : "#2e3440"
    readonly property color bgAltColor: config.bgAltColor ? config.bgAltColor : "#3b4252"
    readonly property color bgElevatedColor: config.bgElevatedColor ? config.bgElevatedColor : "#434c5e"
    readonly property color bgMutedColor: config.bgMutedColor ? config.bgMutedColor : "#4c566a"
    readonly property color fgColor: config.fgColor ? config.fgColor : "#d8dee9"
    readonly property color fgMutedColor: config.fgMutedColor ? config.fgMutedColor : "#4c566a"
    readonly property color fgBrightColor: config.fgBrightColor ? config.fgBrightColor : "#eceff4"
    readonly property color accent: config.accentColor ? config.accentColor : "#88c0d0"
    readonly property color accentAltColor: config.accentAltColor ? config.accentAltColor : "#8fbcbb"
    readonly property color accentStrongColor: config.accentStrongColor ? config.accentStrongColor : "#5e81ac"
    readonly property color strokeColor: config.strokeColor ? config.strokeColor : "#434c5e"
    readonly property color urgentColor: config.urgentColor ? config.urgentColor : "#bf616a"
    readonly property color textPrimary: fgBrightColor
    readonly property color textSecondary: fgMutedColor
    readonly property string uiFont: "Open Sans"

    property date now: new Date()
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property bool showPassword: false
    property bool loginFailed: false
    property bool loggingIn: false
    readonly property bool capsLockOn: typeof keyboard !== "undefined" && keyboard ? keyboard.capsLock : false

    function capitalize(text) {
        if (!text || text.length === 0)
            return text;
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    function dateLine() {
        return capitalize(Qt.formatDate(root.now, "dddd, d MMMM"));
    }

    function submitLogin() {
        if (root.loggingIn)
            return;
        if (passwordField.text.length === 0) {
            passwordField.forceActiveFocus();
            return;
        }
        root.loginFailed = false;
        root.loggingIn = true;
        sddm.login(userCombo.currentText, passwordField.text, root.sessionIndex);
    }

    Component.onCompleted: passwordField.forceActiveFocus()

    Behavior on opacity { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loggingIn = false;
            root.loginFailed = true;
            passwordField.text = "";
            passwordField.forceActiveFocus();
        }
        function onLoginSucceeded() {
            root.loggingIn = false;
            root.loginFailed = false;
            passwordField.text = "";
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // ----------------------------------------------------------- background
    Image {
        anchors.fill: parent
        source: config.background ? config.background : "assets/background-nord.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        cache: true
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(root.bgColor.r, root.bgColor.g, root.bgColor.b, 0.34) }
            GradientStop { position: 0.45; color: Qt.rgba(root.bgColor.r, root.bgColor.g, root.bgColor.b, 0.14) }
            GradientStop { position: 1.0; color: Qt.rgba(root.bgColor.r, root.bgColor.g, root.bgColor.b, 0.74) }
        }
    }

    // ---------------------------------------------------------------- stage
    Item {
        id: stage
        width: 1920
        height: 1080
        anchors.centerIn: parent
        scale: Math.min(root.width / 1920, root.height / 1080)

        // Big clock and date above the card
        Text {
            id: clockText
            anchors.horizontalCenter: parent.horizontalCenter
            y: 62
            text: Qt.formatTime(root.now, "HH:mm")
            color: root.textPrimary
            font.family: root.uiFont
            font.weight: Font.ExtraBold
            font.pixelSize: 148
            font.letterSpacing: -1
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 262
            text: root.dateLine()
            color: root.accent
            font.family: root.uiFont
            font.weight: Font.DemiBold
            font.pixelSize: 34
            font.letterSpacing: 0.5
        }

        // Central highlighted card
        Item {
            id: cardArea
            anchors.horizontalCenter: parent.horizontalCenter
            y: 350
            width: 480
            height: 476

            // soft shadow layers
            Rectangle {
                anchors.fill: parent
                anchors.margins: -10
                anchors.topMargin: -4
                anchors.bottomMargin: -18
                radius: 38
                color: "#33000000"
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: -4
                anchors.topMargin: -2
                anchors.bottomMargin: -8
                radius: 32
                color: "#44000000"
            }

            Rectangle {
                id: card
                anchors.fill: parent
                radius: 28
                color: Qt.rgba(root.bgColor.r, root.bgColor.g, root.bgColor.b, 0.88)
                border.width: 1
                border.color: root.strokeColor

                Rectangle {
                    x: 48
                    y: 0
                    width: parent.width - 96
                    height: 1
                    color: Qt.rgba(root.fgBrightColor.r, root.fgBrightColor.g, root.fgBrightColor.b, 0.12)
                }
            }

            Column {
                id: cardContent
                anchors.horizontalCenter: parent.horizontalCenter
                y: 30
                width: 400
                spacing: 12

                // ---- avatar
                Item {
                    width: cardContent.width
                    height: 104

                    Item {
                        anchors.centerIn: parent
                        width: 104
                        height: 104

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            source: {
                                var icon = avatarCombo.currentText;
                                // SDDM's default silhouette is not a personal avatar.
                                if (!icon || icon.length === 0 || icon.indexOf("/.face.icon") !== -1)
                                    return "assets/avatar.png";
                                return icon;
                            }
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            mipmap: true
                            asynchronous: true
                            visible: false
                            onStatusChanged: {
                                if (status === Image.Error)
                                    source = "assets/avatar.png";
                            }
                        }

                        Rectangle {
                            id: avatarMask
                            anchors.fill: parent
                            radius: width / 2
                            color: "black"
                            visible: false
                            antialiasing: true
                        }

                        OpacityMask {
                            anchors.fill: parent
                            source: avatarImage
                            maskSource: avatarMask
                            cached: false
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: "transparent"
                            border.width: 2
                            border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.55)
                            antialiasing: true
                        }
                    }
                }

                // ---- user name
                Text {
                    width: cardContent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: root.capitalize(userCombo.currentText)
                    color: root.textPrimary
                    font.family: root.uiFont
                    font.weight: Font.DemiBold
                    font.pixelSize: 24
                    elide: Text.ElideRight
                }

                // ---- session pill
                Item {
                    width: cardContent.width
                    height: 40

                    ComboBox {
                        id: sessionCombo
                        anchors.centerIn: parent
                        width: 270
                        height: 40
                        model: sessionModel
                        textRole: "name"
                        currentIndex: root.sessionIndex
                        enabled: sessionModel.count > 1
                        onActivated: function(index) { root.sessionIndex = index }
                        hoverEnabled: true
                        activeFocusOnTab: true

                        background: Rectangle {
                            radius: height / 2
                            color: sessionCombo.hovered ? root.bgElevatedColor : root.bgAltColor
                            border.width: sessionCombo.activeFocus ? 2 : 1
                            border.color: sessionCombo.activeFocus || sessionCombo.popup.visible ? root.accent : root.strokeColor
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        contentItem: Item {
                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 18
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 9

                                Image {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 16
                                    height: 16
                                    source: "assets/icons/monitor.svg"
                                    sourceSize: Qt.size(32, 32)
                                    opacity: 0.9
                                    layer.enabled: true
                                    layer.effect: ColorOverlay { color: root.fgColor }
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: sessionModel.count > 0 && sessionCombo.displayText.length > 0
                                          ? sessionCombo.displayText
                                          : (config.fallbackSession ? config.fallbackSession : "Hyprland")
                                    color: root.textPrimary
                                    font.family: root.uiFont
                                    font.pixelSize: 15
                                    elide: Text.ElideRight
                                }
                            }
                            Image {
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14
                                height: 14
                                source: "assets/icons/chevron-down.svg"
                                sourceSize: Qt.size(28, 28)
                                visible: sessionModel.count > 1
                                layer.enabled: true
                                layer.effect: ColorOverlay { color: root.fgColor }
                                rotation: sessionCombo.popup.visible ? 180 : 0
                                Behavior on rotation { NumberAnimation { duration: 150 } }
                            }
                        }

                        indicator: Item {}

                        delegate: ItemDelegate {
                            required property var model
                            required property int index
                            width: sessionCombo.width - 12
                            height: 36
                            highlighted: sessionCombo.highlightedIndex === index
                            hoverEnabled: true
                            contentItem: Text {
                                text: model.name
                                color: root.textPrimary
                                font.family: root.uiFont
                                font.pixelSize: 14
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }
                            background: Rectangle {
                                radius: 12
                                color: parent.hovered || parent.highlighted ? root.bgElevatedColor : "transparent"
                            }
                            onClicked: {
                                sessionCombo.currentIndex = index;
                                root.sessionIndex = index;
                                sessionCombo.popup.close();
                            }
                        }

                        popup: Popup {
                            y: sessionCombo.height + 6
                            width: sessionCombo.width
                            implicitHeight: Math.min(240, Math.max(60, sessionList.contentHeight + 12))
                            padding: 6
                            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
                            background: Rectangle {
                                color: root.bgColor
                                radius: 16
                                border.width: 1
                                border.color: root.strokeColor
                            }
                            contentItem: ListView {
                                id: sessionList
                                clip: true
                                implicitHeight: contentHeight
                                // Use the model directly: delegateModel hides the
                                // currently selected entry from the dropdown.
                                model: sessionCombo.popup.visible ? sessionCombo.model : null
                                currentIndex: sessionCombo.highlightedIndex
                                boundsBehavior: Flickable.StopAtBounds
                                ScrollIndicator.vertical: ScrollIndicator {}
                            }
                        }
                    }
                }

                // ---- password field
                TextField {
                    id: passwordField
                    width: cardContent.width
                    height: 52
                    placeholderText: "Enter Password"
                    placeholderTextColor: root.fgMutedColor
                    echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "●"
                    font.family: root.uiFont
                    font.pixelSize: 16
                    color: root.textPrimary
                    horizontalAlignment: TextInput.AlignHCenter
                    selectByMouse: true
                    focus: true
                    activeFocusOnTab: true

                    background: Rectangle {
                        radius: 26
                        color: Qt.rgba(root.bgColor.r, root.bgColor.g, root.bgColor.b, 0.93)
                        border.width: root.loginFailed ? 2 : (passwordField.activeFocus ? 2 : 1)
                        border.color: root.loginFailed ? root.urgentColor
                                      : (passwordField.activeFocus ? root.accent : root.strokeColor)
                        Behavior on border.color { ColorAnimation { duration: 120 } }
                    }

                    onAccepted: root.submitLogin()
                    onTextChanged: {
                        if (text.length > 0)
                            root.loginFailed = false;
                    }
                    Keys.onEscapePressed: text = ""
                }

                // ---- show password checkbox
                Item {
                    id: showPasswordRow
                    width: cardContent.width
                    height: 26

                    Rectangle {
                        id: checkBox
                        x: 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        radius: 5
                        color: root.showPassword ? root.accent : "transparent"
                        border.width: showPasswordCheck.activeFocus ? 2 : 1.5
                        border.color: showPasswordCheck.activeFocus ? root.textPrimary
                                      : (root.showPassword ? root.accent : root.strokeColor)

                        Image {
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            source: "assets/icons/check.svg"
                            sourceSize: Qt.size(24, 24)
                            visible: root.showPassword
                            layer.enabled: true
                            layer.effect: ColorOverlay { color: root.bgColor }
                        }
                    }

                    Text {
                        x: 30
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Show password"
                        color: showPasswordCheck.activeFocus ? root.textPrimary : root.textSecondary
                        font.family: root.uiFont
                        font.pixelSize: 14
                    }

                    // Real control so Qt puts it into the Tab focus chain.
                    CheckBox {
                        id: showPasswordCheck
                        anchors.fill: parent
                        checked: root.showPassword
                        onToggled: root.showPassword = checked
                        activeFocusOnTab: true
                        indicator: null
                        contentItem: null
                        background: null
                        Keys.onReturnPressed: checked = !checked
                        Keys.onEnterPressed: checked = !checked
                    }
                }

                // ---- status / error line
                Item {
                    width: cardContent.width
                    height: 22

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.loginFailed ? "Incorrect password. Try again." : (root.capsLockOn ? "Caps Lock is on" : "")
                        color: root.loginFailed ? root.urgentColor : root.textSecondary
                        font.family: root.uiFont
                        font.pixelSize: 14
                        elide: Text.ElideRight
                    }
                }

                // ---- full-width login button
                Button {
                    id: loginButton
                    width: cardContent.width
                    height: 52
                    opacity: root.loggingIn ? 0.65 : 1
                    activeFocusOnTab: true
                    onClicked: root.submitLogin()
                    Keys.onReturnPressed: root.submitLogin()
                    Keys.onEnterPressed: root.submitLogin()

                    background: Rectangle {
                        radius: 26
                        color: loginButton.down ? Qt.darker(root.accent, 1.08)
                               : (loginButton.hovered ? Qt.lighter(root.accent, 1.08) : root.accent)
                        border.width: loginButton.activeFocus ? 2 : 0
                        border.color: root.textPrimary
                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    contentItem: Text {
                        text: root.loggingIn ? "Logging in…" : "Login"
                        color: root.bgColor
                        font.family: root.uiFont
                        font.weight: Font.DemiBold
                        font.pixelSize: 17
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        // Power actions below the card
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 872
            spacing: 24

            PowerButton {
                label: "Shutdown"
                iconSource: "assets/icons/power.svg"
                available: sddm.canPowerOff
                onActivated: sddm.powerOff()
            }
            PowerButton {
                label: "Reboot"
                iconSource: "assets/icons/reboot.svg"
                available: sddm.canReboot
                onActivated: sddm.reboot()
            }
            PowerButton {
                label: "Suspend"
                iconSource: "assets/icons/suspend.svg"
                available: sddm.canSuspend
                onActivated: sddm.suspend()
            }
            PowerButton {
                label: "Hibernate"
                iconSource: "assets/icons/hibernate.svg"
                available: sddm.canHibernate
                onActivated: sddm.hibernate()
            }
        }
    }

    // Hidden helpers: give us the current user name, avatar path and session
    // name from the SDDM models without depending on model internals.
    ComboBox {
        id: userCombo
        visible: false
        model: userModel
        textRole: "name"
        currentIndex: userModel && userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    }

    ComboBox {
        id: avatarCombo
        visible: false
        model: userModel
        textRole: "icon"
        currentIndex: userCombo.currentIndex
    }

    // ------------------------------------------------------- power button
    component PowerButton: Item {
        id: button

        property string label: ""
        property url iconSource: ""
        property bool available: true
        signal activated()

        width: 104
        height: 114

        Rectangle {
            id: circle
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            width: 72
            height: 72
            radius: 36
            color: keyButton.hovered || keyButton.activeFocus
                   ? root.bgElevatedColor
                   : Qt.rgba(root.bgAltColor.r, root.bgAltColor.g, root.bgAltColor.b, 0.6)
            border.width: keyButton.activeFocus ? 2 : 1
            border.color: keyButton.activeFocus ? root.fgBrightColor
                          : (keyButton.hovered ? root.accent : root.strokeColor)
            opacity: button.available ? 1 : 0.65
            Behavior on color { ColorAnimation { duration: 120 } }

            Image {
                anchors.centerIn: parent
                width: 30
                height: 30
                source: button.iconSource
                sourceSize: Qt.size(52, 52)
                opacity: button.available ? 1 : 0.7
                layer.enabled: true
                layer.effect: ColorOverlay { color: root.fgColor }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 84
            text: button.label
            color: root.fgColor
            font.family: "Open Sans"
            font.pixelSize: 16
            opacity: button.available ? 0.92 : 0.55
        }

        // Real control so Qt puts every power action into the Tab focus chain.
        Button {
            id: keyButton
            anchors.fill: parent
            enabled: button.available
            activeFocusOnTab: true
            background: null
            contentItem: null
            onClicked: button.activated()
            Keys.onReturnPressed: if (button.available) button.activated()
            Keys.onEnterPressed: if (button.available) button.activated()
        }
    }
}
