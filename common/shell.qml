import QtQuick
import QtQuick.Controls
import QtQuick.Particles
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Io
import Quickshell.Widgets

ShellRoot {
    id: root

    // Путь к обоям (оставьте пустым "" для однотонного фона Catppuccin Mocha)
    readonly property string wallpaperPath: "/home/" + Quickshell.env("USER") + "/quickshell/Lock-screen/wall.png"
    readonly property string avatarConfigFile: "/home/" + Quickshell.env("USER") + "/.config/quickshell/avatar_path"

    // Палитра Catppuccin Mocha
    readonly property color mochaBase: "#1e1e2e"
    readonly property color mochaMantle: "#181825"
    readonly property color mochaSurface0: "#313244"
    readonly property color mochaSurface1: "#45475a"
    readonly property color mochaSubtext0: "#a6adc8"
    readonly property color mochaText: "#cdd6f4"
    readonly property color mochaLavender: "#b4befe"
    readonly property color mochaMauve: "#cba6f7"
    readonly property color mochaTeal: "#94e2d5"
    readonly property color mochaPeach: "#fab387"
    readonly property color mochaRed: "#f38ba8"

    // Состояние пароля, статусов, раскладки, аватарки и анимации входа в сессию
    property string currentPassword: ""
    property string statusMessage: ""
    property bool hasError: false
    property bool isEnteringSession: false
    property string hoveredPowerLabel: ""
    property color hoveredPowerColor: root.mochaLavender
    property string currentTimeText: Qt.formatDateTime(new Date(), "hh:mm")
    property string currentDateText: Qt.formatDateTime(new Date(), "dddd, d MMMM")
    property string layoutCode: detectInitialLayout()

    // Состояние сессий (по умолчанию Niri)
    property int selectedSessionIndex: 0
    property bool sessionPickerOpen: false
    property var sessions: [
        { "name": "Niri", "exec": "niri-session", "type": "Wayland" }
    ]

    readonly property var activeSession: (root.sessions && root.sessions.length > 0)
        ? root.sessions[Math.max(0, Math.min(root.selectedSessionIndex, root.sessions.length - 1))]
        : { "name": "Niri", "exec": "niri-session", "type": "Wayland" }

    // Путь к аватарке, состояние панели и мини-проводника
    property string avatarPath: ""
    property bool avatarPickerOpen: false
    property string customAvatarInput: ""
    property string browseDir: "/home/" + (Quickshell.env("USER") || "user") + "/Pictures"
    property string hoveredPreviewPath: ""

    readonly property string username: Quickshell.env("USER") || "user"
    readonly property string userInitial: username.length > 0 ? username.charAt(0).toUpperCase() : "U"

    ListModel {
        id: explorerModel
    }

    function toFileUrl(path) {
        if (!path || path.length === 0) return "";
        return path.startsWith("file://") ? path : "file://" + path;
    }

    function parentDirectory(path) {
        if (!path || path === "/") return "/";
        var trimmed = path.endsWith("/") && path.length > 1 ? path.slice(0, -1) : path;
        var idx = trimmed.lastIndexOf("/");
        if (idx <= 0) return "/";
        return trimmed.slice(0, idx);
    }

    function openDirectory(dirPath) {
        var target = (dirPath && dirPath.length > 0) ? dirPath : ("/home/" + root.username);
        root.browseDir = target;
        root.hoveredPreviewPath = "";
        listDirProcess.command = [
            "sh", "-c",
            "if [ -d \"$1\" ]; then " +
            "for d in \"$1\"/*/; do [ -d \"$d\" ] && printf 'D\\t%s\\n' \"${d%/}\"; done; " +
            "for f in \"$1\"/*; do [ -f \"$f\" ] && printf 'F\\t%s\\n' \"$f\"; done; " +
            "fi",
            "--",
            target
        ];
        listDirProcess.running = false;
        listDirProcess.running = true;
    }

    function isImageFile(filePath) {
        var lower = (filePath || "").toLowerCase();
        return lower.endsWith(".png") ||
               lower.endsWith(".jpg") ||
               lower.endsWith(".jpeg") ||
               lower.endsWith(".webp") ||
               lower.endsWith(".gif") ||
               lower.endsWith(".bmp");
    }

    function applyAvatarPath(newPath) {
        var cleaned = (newPath || "").trim();
        root.avatarPath = cleaned;
        root.customAvatarInput = cleaned;
        saveAvatarProcess.command = [
            "sh", "-c",
            "mkdir -p \"$(dirname \"$1\")\" && printf '%s\\n' \"$2\" > \"$1\"",
            "--",
            root.avatarConfigFile,
            cleaned
        ];
        saveAvatarProcess.running = false;
        saveAvatarProcess.running = true;
    }

    function runSystemctlAction(args, label) {
        if (root.isEnteringSession || systemctlProcess.running) return;
        root.avatarPickerOpen = false;
        root.sessionPickerOpen = false;
        root.hoveredPreviewPath = "";
        root.hasError = false;
        root.statusMessage = label + "...";
        systemctlProcess.command = ["systemctl"].concat(args);
        systemctlProcess.running = true;
    }

    function detectInitialLayout() {
        var xkb = (Quickshell.env("XKB_DEFAULT_LAYOUT") || "").toUpperCase();
        if (xkb.startsWith("RU")) return "RU";
        if (xkb.startsWith("US") || xkb.startsWith("GB") || xkb.startsWith("EN")) return "EN";
        var locale = (Quickshell.env("LC_CTYPE") || Quickshell.env("LANG") || "").toUpperCase();
        return locale.startsWith("RU") ? "RU" : "EN";
    }

    function toggleLayout() {
        root.layoutCode = (root.layoutCode === "EN") ? "RU" : "EN";
    }

    function cycleSession() {
        if (!root.sessions || root.sessions.length <= 1) return;
        root.selectedSessionIndex = (root.selectedSessionIndex + 1) % root.sessions.length;
    }

    // Сигналы для синхронизации анимаций звездочек на всех мониторах
    signal starAdded()
    signal starRemoved(int removedIndex)
    signal starsCleared(int oldCount)

    // Поиск установленных сессий Wayland и X11 (Niri ставится первым)
    Process {
        id: discoverSessionsProcess
        command: [
            "sh", "-c",
            "for dir in /usr/share/wayland-sessions /usr/share/xsessions; do " +
            "  [ -d \"$dir\" ] || continue; " +
            "  kind=\"Wayland\"; echo \"$dir\" | grep -q 'xsessions' && kind=\"X11\"; " +
            "  for f in \"$dir\"/*.desktop; do " +
            "    [ -f \"$f\" ] || continue; " +
            "    name=$(awk -F= '/^Name=/{print $2; exit}' \"$f\"); " +
            "    execCmd=$(awk -F= '/^Exec=/{print $2; exit}' \"$f\"); " +
            "    [ -n \"$name\" ] && [ -n \"$execCmd\" ] && printf '%s\\t%s\\t%s\\n' \"$name\" \"$execCmd\" \"$kind\"; " +
            "  done; " +
            "done"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = (this.text || "").split("\n");
                var found = [];
                var seen = {};
                var niriIdx = -1;

                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (!line) continue;
                    var parts = line.split("\t");
                    if (parts.length < 2) continue;
                    var sName = parts[0].trim();
                    var sExec = parts[1].trim();
                    var sType = parts.length > 2 ? parts[2].trim() : "Wayland";
                    var key = sName.toLowerCase() + "|" + sExec;
                    if (seen[key]) continue;
                    seen[key] = true;

                    var entry = { "name": sName, "exec": sExec, "type": sType };
                    if (sName.toLowerCase().indexOf("niri") !== -1 && niriIdx === -1) {
                        found.unshift(entry);
                        niriIdx = 0;
                    } else {
                        found.push(entry);
                    }
                }

                if (found.length > 0) {
                    root.sessions = found;
                    root.selectedSessionIndex = 0;
                }
            }
        }
    }

    // Запуск выбранной сессии после завершения анимации входа в Niri
    Process {
        id: launchSessionProcess
        running: false
        onExited: (code, status) => {
            if (code !== 0) {
                root.isEnteringSession = false;
                root.hasError = true;
                root.statusMessage = "Не удалось запустить сессию (" + code + ")";
                hiddenInput.forceActiveFocus();
            } else {
                Qt.quit();
            }
        }
    }

    // Выполнение действий питания и сессии строго через systemctl
    Process {
        id: systemctlProcess
        running: false
        stderr: StdioCollector {
            onStreamFinished: {
                var errText = (this.text || "").trim();
                if (errText.length > 0 && systemctlProcess.exitCode !== 0) {
                    root.hasError = true;
                    root.statusMessage = "systemctl: " + errText.split("\n")[0];
                    hiddenInput.forceActiveFocus();
                }
            }
        }
        onExited: (code, status) => {
            if (code !== 0) {
                root.hasError = true;
                if (!root.statusMessage || !root.statusMessage.startsWith("systemctl:")) {
                    root.statusMessage = "Ошибка systemctl (" + code + ")";
                }
                hiddenInput.forceActiveFocus();
            }
        }
    }

    // Чтение сохраненного пути аватарки при старте
    Process {
        id: loadAvatarProcess
        command: [
            "sh", "-c",
            "if [ -f \"$1\" ]; then cat \"$1\"; elif [ -f \"$2\" ]; then printf '%s\\n' \"$2\"; fi",
            "--",
            root.avatarConfigFile,
            "/home/" + root.username + "/.face"
        ]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var loaded = (this.text || "").trim();
                if (loaded.length > 0) {
                    root.avatarPath = loaded;
                    root.customAvatarInput = loaded;
                }
            }
        }
    }

    // Сканирование каталога для мини-проводника
    Process {
        id: listDirProcess
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                explorerModel.clear();
                var lines = (this.text || "").split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i];
                    if (!line || line.length < 3) continue;
                    var tabIdx = line.indexOf("\t");
                    if (tabIdx <= 0) continue;
                    var kind = line.slice(0, tabIdx);
                    var fullPath = line.slice(tabIdx + 1);
                    var slashIdx = fullPath.lastIndexOf("/");
                    var baseName = slashIdx >= 0 ? fullPath.slice(slashIdx + 1) : fullPath;
                    if (!baseName || baseName.startsWith(".")) continue;

                    if (kind === "D") {
                        explorerModel.append({
                            "isDir": true,
                            "name": baseName,
                            "path": fullPath
                        });
                    } else if (kind === "F" && root.isImageFile(fullPath)) {
                        explorerModel.append({
                            "isDir": false,
                            "name": baseName,
                            "path": fullPath
                        });
                    }
                }
            }
        }
    }

    // Сохранение пути аватарки на диск
    Process {
        id: saveAvatarProcess
        running: false
    }

    // Обновление часов и даты каждую секунду
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var now = new Date();
            root.currentTimeText = Qt.formatDateTime(now, "hh:mm");
            root.currentDateText = Qt.formatDateTime(now, "dddd, d MMMM");
        }
    }

    // Таймер запуска выбранной сессии по завершении анимации входа
    Timer {
        id: launchSessionTimer
        interval: 680
        repeat: false
        onTriggered: {
            var cmd = root.activeSession ? root.activeSession.exec : "niri-session";
            launchSessionProcess.command = ["sh", "-c", "exec " + cmd];
            launchSessionProcess.running = true;
        }
    }

    function beginSessionEntry() {
        if (root.isEnteringSession) return;
        root.avatarPickerOpen = false;
        root.sessionPickerOpen = false;
        root.hoveredPreviewPath = "";
        root.statusMessage = "Вход в " + root.activeSession.name + "...";
        root.isEnteringSession = true;
        niriEntryAnim.restart();
        launchSessionTimer.start();
    }

    PamContext {
        id: pam
        configDirectory: "/etc/pam.d"
        config: "login"
        user: root.username

        onPamMessage: {
            if (pam.responseRequired) {
                pam.respond(root.currentPassword);
            }
        }

        onCompleted: (result) => {
            if (result === PamResult.Success) {
                root.beginSessionEntry();
            } else {
                var count = Math.min(root.currentPassword.length, 20);
                root.currentPassword = "";
                root.hasError = true;
                root.statusMessage = (result === PamResult.Error)
                    ? "Ошибка PAM"
                    : "Неверный пароль";
                root.starsCleared(count);
            }
        }
    }

    PanelWindow {
        id: greeterWindow
        screen: Quickshell.screens[0]

        WlrLayershell.namespace: "quickshell-greeter"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        color: root.mochaBase
        exclusiveZone: -1

        Item {
            id: screenRoot
            anchors.fill: parent

            property bool entered: false
            property real portalProgress: 0.0
            property real railSpread: 0.0

            Component.onCompleted: {
                entered = true;
                hiddenInput.forceActiveFocus();
            }

            // Анимация входа в сессию Niri: направляющие полосы сходятся и раскрывается портал
            ParallelAnimation {
                id: niriEntryAnim

                NumberAnimation {
                    target: screenRoot
                    property: "railSpread"
                    from: 0.0
                    to: 1.0
                    duration: 520
                    easing.type: Easing.OutQuint
                }

                SequentialAnimation {
                    PauseAnimation { duration: 160 }
                    NumberAnimation {
                        target: screenRoot
                        property: "portalProgress"
                        from: 0.0
                        to: 1.0
                        duration: 520
                        easing.type: Easing.InOutQuint
                    }
                }
            }

            // Непрозрачный базовый слой Catppuccin Mocha
            Rectangle {
                anchors.fill: parent
                color: root.mochaBase
            }

            // Слой обоев
            Image {
                id: wallpaperImg
                anchors.fill: parent
                source: root.toFileUrl(root.wallpaperPath)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
                scale: root.isEnteringSession ? 1.08 : 1.0
                opacity: root.isEnteringSession ? 0.0 : (screenRoot.entered ? 1.0 : 0.0)

                Behavior on scale {
                    NumberAnimation { duration: 650; easing.type: Easing.OutQuint }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 420; easing.type: Easing.OutCubic }
                }
            }

            // Полупрозрачная тонировка поверх обоев
            Rectangle {
                anchors.fill: parent
                color: root.mochaBase
                opacity: root.isEnteringSession ? 0.85 : (wallpaperImg.status === Image.Ready ? 0.52 : 0.0)
                Behavior on opacity { NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }
            }

            // Центральный блок авторизации с аватаркой пользователя
            Column {
                id: authColumn
                anchors.centerIn: parent
                spacing: 16
                opacity: (!root.isEnteringSession && screenRoot.entered) ? 1.0 : 0.0
                scale: root.isEnteringSession ? 0.86 : (screenRoot.entered ? 1.0 : 0.98)
                transformOrigin: Item.Center

                Behavior on opacity {
                    NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
                }
                Behavior on scale {
                    NumberAnimation { duration: 360; easing.type: Easing.OutQuint }
                }

                // Аватар пользователя с кнопкой вызова мини-проводника
                Item {
                    id: avatarContainer
                    width: 96
                    height: 96
                    anchors.horizontalCenter: parent.horizontalCenter

                    readonly property string activePreviewSource: {
                        if (root.avatarPickerOpen && root.hoveredPreviewPath.length > 0) {
                            return root.hoveredPreviewPath;
                        }
                        return root.avatarPath;
                    }
                    property bool hasValidAvatar: activePreviewSource.length > 0 && avatarImage.status === Image.Ready

                    function togglePicker() {
                        root.sessionPickerOpen = false;
                        root.avatarPickerOpen = !root.avatarPickerOpen;
                        if (root.avatarPickerOpen) {
                            root.customAvatarInput = root.avatarPath;
                            root.openDirectory(root.browseDir);
                        } else {
                            root.hoveredPreviewPath = "";
                            hiddenInput.forceActiveFocus();
                        }
                    }

                    ClippingRectangle {
                        id: avatarFrame
                        anchors.fill: parent
                        radius: Math.round(width / 2)
                        color: Qt.rgba(0.09, 0.09, 0.14, 0.92)
                        border.width: 3
                        border.color: {
                            if (pam.active) return root.mochaMauve;
                            if (root.hasError) return root.mochaRed;
                            if (root.avatarPickerOpen) return root.mochaTeal;
                            return root.mochaLavender;
                        }

                        Behavior on border.color {
                            ColorAnimation { duration: 220; easing.type: Easing.OutCubic }
                        }

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            source: root.toFileUrl(avatarContainer.activePreviewSource)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                            visible: avatarContainer.hasValidAvatar
                        }

                        Text {
                            anchors.centerIn: parent
                            text: root.userInitial
                            visible: !avatarContainer.hasValidAvatar
                            color: root.mochaLavender
                            font.pixelSize: 34
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: avatarContainer.togglePicker()
                        }
                    }

                    // Бейдж открытия мини-проводника
                    Rectangle {
                        width: 28
                        height: 28
                        radius: 14
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        color: editMouseArea.containsMouse ? root.mochaLavender : root.mochaSurface0
                        border.width: 2
                        border.color: root.mochaMantle

                        Behavior on color { ColorAnimation { duration: 160 } }

                        Text {
                            anchors.centerIn: parent
                            text: ""
                            color: editMouseArea.containsMouse ? root.mochaBase : root.mochaText
                            font.pixelSize: 13
                            font.bold: true
                        }

                        MouseArea {
                            id: editMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: avatarContainer.togglePicker()
                        }
                    }
                }

                // Выпадающая панель с мини-проводником по каталогам
                Rectangle {
                    id: avatarPickerPanel
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 400
                    height: root.avatarPickerOpen ? pickerColumn.implicitHeight + 28 : 0
                    opacity: root.avatarPickerOpen ? 1.0 : 0.0
                    visible: height > 1
                    clip: true
                    radius: 16
                    color: Qt.rgba(0.09, 0.09, 0.14, 0.96)
                    border.width: 1
                    border.color: root.mochaSurface1

                    Behavior on height {
                        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                    }

                    Column {
                        id: pickerColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 10

                        Text {
                            text: "Проводник"
                            color: root.mochaText
                            font.pixelSize: 13
                            font.bold: true
                        }

                        Row {
                            width: parent.width
                            spacing: 6

                            Rectangle {
                                height: 26
                                width: 34
                                radius: 7
                                color: upArea.containsMouse ? root.mochaSurface1 : root.mochaSurface0

                                Text {
                                    anchors.centerIn: parent
                                    text: ".."
                                    color: root.mochaLavender
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: upArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.openDirectory(root.parentDirectory(root.browseDir))
                                }
                            }

                            Rectangle {
                                height: 26
                                width: 34
                                radius: 7
                                color: homeArea.containsMouse ? root.mochaSurface1 : root.mochaSurface0

                                Text {
                                    anchors.centerIn: parent
                                    text: "~"
                                    color: root.mochaTeal
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: homeArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.openDirectory("/home/" + root.username)
                                }
                            }

                            Rectangle {
                                height: 26
                                width: parent.width - 142
                                radius: 7
                                color: root.mochaMantle
                                border.width: 1
                                border.color: root.mochaSurface0
                                clip: true

                                Text {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.margins: 8
                                    text: root.browseDir
                                    color: root.mochaSubtext0
                                    font.pixelSize: 11
                                    elide: Text.ElideLeft
                                }
                            }

                            Rectangle {
                                height: 26
                                width: 62
                                radius: 7
                                color: resetArea.containsMouse ? root.mochaRed : root.mochaSurface0

                                Text {
                                    anchors.centerIn: parent
                                    text: "Сброс"
                                    color: resetArea.containsMouse ? root.mochaBase : root.mochaSubtext0
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                MouseArea {
                                    id: resetArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.applyAvatarPath("");
                                        root.avatarPickerOpen = false;
                                        root.hoveredPreviewPath = "";
                                        hiddenInput.forceActiveFocus();
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: 170
                            radius: 10
                            color: root.mochaMantle
                            border.width: 1
                            border.color: root.mochaSurface0
                            clip: true

                            ListView {
                                id: explorerListView
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 4
                                model: explorerModel
                                boundsBehavior: Flickable.StopAtBounds

                                ScrollBar.vertical: ScrollBar {
                                    policy: ScrollBar.AsNeeded
                                }

                                delegate: Rectangle {
                                    width: explorerListView.width - (explorerListView.contentHeight > explorerListView.height ? 12 : 0)
                                    height: 30
                                    radius: 7
                                    color: {
                                        if (itemArea.containsMouse) return root.mochaSurface0;
                                        if (!model.isDir && root.avatarPath === model.path) return Qt.rgba(0.58, 0.89, 0.84, 0.16);
                                        return "transparent";
                                    }

                                    Row {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 8

                                        Text {
                                            width: 16
                                            text: model.isDir ? "▸" : "•"
                                            color: model.isDir ? root.mochaMauve : root.mochaTeal
                                            font.pixelSize: 13
                                            font.bold: true
                                        }

                                        Text {
                                            width: parent.width - 24
                                            text: model.isDir ? (model.name + "/") : model.name
                                            color: model.isDir ? root.mochaLavender : root.mochaText
                                            font.pixelSize: 12
                                            font.bold: model.isDir
                                            elide: Text.ElideRight
                                        }
                                    }

                                    MouseArea {
                                        id: itemArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor

                                        onEntered: {
                                            if (!model.isDir) {
                                                root.hoveredPreviewPath = model.path;
                                            }
                                        }
                                        onExited: {
                                            if (root.hoveredPreviewPath === model.path) {
                                                root.hoveredPreviewPath = "";
                                            }
                                        }
                                        onClicked: {
                                            if (model.isDir) {
                                                root.openDirectory(model.path);
                                            } else {
                                                root.applyAvatarPath(model.path);
                                                root.hoveredPreviewPath = "";
                                                root.avatarPickerOpen = false;
                                                hiddenInput.forceActiveFocus();
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: listDirProcess.running ? "Сканирование..." : "Нет папок или изображений"
                                visible: explorerModel.count === 0
                                color: root.mochaSubtext0
                                font.pixelSize: 12
                            }
                        }
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.username
                    color: root.mochaText
                    font.pixelSize: 22
                    font.bold: true
                }

                // Выпадающий список доступных сессий (если установлена не только Niri)
                Rectangle {
                    id: sessionMenuBox
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 240
                    height: root.sessionPickerOpen ? root.sessions.length * 34 + 12 : 0
                    opacity: root.sessionPickerOpen ? 1.0 : 0.0
                    visible: height > 1
                    clip: true
                    radius: 12
                    color: Qt.rgba(0.09, 0.09, 0.14, 0.95)
                    border.width: 1
                    border.color: root.mochaSurface1

                    Behavior on height {
                        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }

                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 12
                        spacing: 4

                        Repeater {
                            model: root.sessions

                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                width: sessionMenuBox.width - 12
                                height: 30
                                radius: 8

                                readonly property bool isSelected: index === root.selectedSessionIndex
                                color: sessItemArea.containsMouse ? root.mochaSurface0 : (isSelected ? Qt.rgba(0.71, 0.75, 0.99, 0.14) : "transparent")

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    Rectangle {
                                        width: 6
                                        height: 6
                                        radius: 3
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: isSelected ? root.mochaMauve : root.mochaSubtext0
                                    }

                                    Text {
                                        width: parent.width - 68
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.name
                                        color: isSelected ? root.mochaText : root.mochaSubtext0
                                        font.pixelSize: 12
                                        font.bold: isSelected
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.type
                                        color: root.mochaTeal
                                        font.pixelSize: 10
                                    }
                                }

                                MouseArea {
                                    id: sessItemArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.selectedSessionIndex = index;
                                        root.sessionPickerOpen = false;
                                        hiddenInput.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }
                }

                // Капсула ввода пароля
                Rectangle {
                    id: pillBox
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 52
                    property int visibleCount: Math.min(root.currentPassword.length, 20)
                    width: Math.min(440, Math.max(240, visibleCount * 20 + 72))
                    radius: 26
                    color: Qt.rgba(0.09, 0.09, 0.14, 0.88)

                    border.width: 2
                    border.color: {
                        if (root.isEnteringSession) return root.mochaTeal;
                        if (pam.active) return root.mochaMauve;
                        if (root.hasError) return root.mochaRed;
                        if (hiddenInput.activeFocus) return root.mochaLavender;
                        return root.mochaSurface1;
                    }

                    Behavior on width {
                        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                    }
                    Behavior on border.color {
                        ColorAnimation { duration: 220; easing.type: Easing.OutCubic }
                    }

                    // Уменьшенные частицы распада звездочек
                    ParticleSystem {
                        id: particleSys
                    }

                    ItemParticle {
                        system: particleSys
                        delegate: Rectangle {
                            width: 2
                            height: 2
                            radius: 1
                            color: Qt.hsla(0.73 + Math.random() * 0.12, 0.85, 0.80, 1.0)
                        }
                    }

                    Gravity {
                        system: particleSys
                        magnitude: 115
                        angle: 90
                    }

                    Emitter {
                        id: dotEmitter
                        system: particleSys
                        enabled: false
                        lifeSpan: 460
                        lifeSpanVariation: 140
                        size: 2.5
                        endSize: 0
                        velocity: AngleDirection {
                            angle: 270
                            angleVariation: 180
                            magnitude: 45
                            magnitudeVariation: 28
                        }
                    }

                    // Статусный текст
                    Text {
                        anchors.centerIn: parent
                        text: root.statusMessage
                        color: root.isEnteringSession ? root.mochaTeal : (root.hasError ? root.mochaRed : root.mochaMauve)
                        font.pixelSize: 15
                        opacity: ((root.currentPassword.length === 0 || root.isEnteringSession) && root.statusMessage.length > 0) ? 1.0 : 0.0

                        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 200 } }
                    }

                    // Слой звездочек с независимыми координатами
                    Item {
                        id: starsCanvas
                        anchors.fill: parent
                        clip: true
                        opacity: root.isEnteringSession ? 0.0 : 1.0

                        Behavior on opacity { NumberAnimation { duration: 160 } }

                        readonly property real step: 20
                        readonly property real starBoxSize: 16

                        ListModel {
                            id: starModel
                        }

                        Connections {
                            target: root

                            function onStarAdded() {
                                if (starModel.count < 20) {
                                    starModel.append({ "uid": Date.now() + Math.random() });
                                }
                            }

                            function onStarRemoved(removedIndex) {
                                if (starModel.count > 0) {
                                    var idx = starModel.count - 1;
                                    var totalW = starModel.count * starsCanvas.step;
                                    var startX = (pillBox.width - totalW) / 2;
                                    dotEmitter.x = startX + idx * starsCanvas.step + starsCanvas.step / 2;
                                    dotEmitter.y = pillBox.height / 2;
                                    dotEmitter.width = 4;
                                    dotEmitter.height = 4;
                                    dotEmitter.burst(14);

                                    starModel.remove(idx);
                                }
                            }

                            function onStarsCleared(oldCount) {
                                if (oldCount > 0) {
                                    var totalW = oldCount * starsCanvas.step;
                                    dotEmitter.x = pillBox.width / 2;
                                    dotEmitter.y = pillBox.height / 2;
                                    dotEmitter.width = Math.max(16, totalW);
                                    dotEmitter.height = 6;
                                    dotEmitter.burst(32);
                                }
                                starModel.clear();
                            }
                        }

                        Repeater {
                            model: starModel

                            delegate: Item {
                                id: starDelegate
                                width: starsCanvas.starBoxSize
                                height: starsCanvas.starBoxSize
                                y: (pillBox.height - height) / 2

                                property real totalWidth: starModel.count * starsCanvas.step
                                property real startX: (pillBox.width - totalWidth) / 2
                                x: startX + index * starsCanvas.step + (starsCanvas.step - width) / 2

                                Behavior on x {
                                    NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                                }

                                Text {
                                    id: starGlyph
                                    anchors.centerIn: parent
                                    text: "✦"
                                    font.pixelSize: 15
                                    color: pam.active ? root.mochaMauve : root.mochaLavender
                                    transformOrigin: Item.Center

                                    scale: 0.0
                                    opacity: 0.0

                                    Component.onCompleted: {
                                        scale = 1.0;
                                        opacity = 1.0;
                                    }

                                    Behavior on scale {
                                        NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                                    }
                                    Behavior on opacity {
                                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                                    }
                                    Behavior on color {
                                        ColorAnimation { duration: 200 }
                                    }
                                }
                            }
                        }
                    }

                    // Невидимое поле ввода
                    TextInput {
                        id: hiddenInput
                        anchors.fill: parent
                        opacity: 0
                        focus: !root.avatarPickerOpen && !root.sessionPickerOpen
                        enabled: !pam.active && !root.isEnteringSession && !root.avatarPickerOpen && !root.sessionPickerOpen
                        text: root.currentPassword

                        Keys.onPressed: (event) => {
                            if ((event.key === Qt.Key_Shift && (event.modifiers & Qt.AltModifier || event.modifiers & Qt.ControlModifier)) ||
                                ((event.key === Qt.Key_Alt || event.key === Qt.Key_Control) && (event.modifiers & Qt.ShiftModifier))) {
                                root.toggleLayout();
                                event.accepted = true;
                            }
                        }

                        onTextEdited: {
                            var oldLen = root.currentPassword.length;
                            var newLen = text.length;
                            root.currentPassword = text;
                            root.hasError = false;
                            root.statusMessage = "";

                            if (newLen > oldLen) {
                                var diff = newLen - oldLen;
                                for (var i = 0; i < diff; i++) {
                                    root.starAdded();
                                }
                            } else if (newLen < oldLen) {
                                var remDiff = oldLen - newLen;
                                for (var j = 0; j < remDiff; j++) {
                                    root.starRemoved(newLen + j);
                                }
                            }
                        }

                        onAccepted: {
                            if (root.currentPassword.length > 0 && !pam.active && !root.isEnteringSession) {
                                root.hasError = false;
                                root.statusMessage = "Проверка...";
                                pam.start();
                            }
                        }

                        Component.onCompleted: forceActiveFocus()
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.avatarPickerOpen = false;
                            root.sessionPickerOpen = false;
                            root.hoveredPreviewPath = "";
                            hiddenInput.forceActiveFocus();
                        }
                    }
                }
            }

            // Нижняя секция: сессия + раскладка + панель systemctl и крупные часы
            Column {
                id: bottomSection
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: (screenRoot.entered && !root.isEnteringSession) ? 32 : -40
                spacing: 12
                opacity: (!root.isEnteringSession && screenRoot.entered) ? 1.0 : 0.0

                Behavior on anchors.bottomMargin {
                    NumberAnimation { duration: 420; easing.type: Easing.OutQuint }
                }
                Behavior on opacity {
                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                }

                // Подсказка активного действия при наведении на иконку systemctl
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 24
                    width: hoverHintText.implicitWidth + 18
                    radius: 8
                    color: Qt.rgba(0.09, 0.09, 0.14, 0.90)
                    border.width: 1
                    border.color: root.hoveredPowerColor
                    opacity: root.hoveredPowerLabel.length > 0 ? 1.0 : 0.0
                    visible: opacity > 0.01

                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Text {
                        id: hoverHintText
                        anchors.centerIn: parent
                        text: root.hoveredPowerLabel
                        color: root.hoveredPowerColor
                        font.pixelSize: 11
                        font.bold: true
                    }
                }

                // Строка управления снизу: сессия + раскладка + иконки systemctl
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10

                    // Селектор сессии (по умолчанию Niri)
                    Rectangle {
                        id: sessionBadge
                        anchors.verticalCenter: parent.verticalCenter
                        height: 42
                        width: sessionRow.implicitWidth + 26
                        radius: 12
                        color: Qt.rgba(0.09, 0.09, 0.14, 0.88)
                        border.width: 1
                        border.color: root.sessionPickerOpen ? root.mochaTeal : root.mochaMauve
                        transformOrigin: Item.Center

                        scale: sessionMouseArea.containsMouse ? 1.08 : 1.0

                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 180 } }

                        Row {
                            id: sessionRow
                            anchors.centerIn: parent
                            spacing: 8

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                anchors.verticalCenter: parent.verticalCenter
                                color: root.mochaMauve
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.activeSession.name
                                color: root.mochaText
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: sessionMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.avatarPickerOpen = false;
                                if (root.sessions.length > 1) {
                                    root.sessionPickerOpen = !root.sessionPickerOpen;
                                } else {
                                    root.cycleSession();
                                }
                                hiddenInput.forceActiveFocus();
                            }
                        }
                    }

                    // Виджет раскладки клавиатуры
                    Rectangle {
                        id: layoutBadge
                        anchors.verticalCenter: parent.verticalCenter
                        height: 42
                        width: layoutRow.implicitWidth + 26
                        radius: 12
                        color: Qt.rgba(0.09, 0.09, 0.14, 0.88)
                        border.width: 1
                        border.color: root.layoutCode === "RU" ? root.mochaTeal : root.mochaLavender
                        transformOrigin: Item.Center

                        scale: layoutMouseArea.containsMouse ? 1.12 : 1.0

                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on border.color { ColorAnimation { duration: 180 } }

                        Row {
                            id: layoutRow
                            anchors.centerIn: parent
                            spacing: 8

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                anchors.verticalCenter: parent.verticalCenter
                                color: root.layoutCode === "RU" ? root.mochaTeal : root.mochaLavender

                                Behavior on color { ColorAnimation { duration: 180 } }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.layoutCode
                                color: root.mochaText
                                font.pixelSize: 13
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: layoutMouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.toggleLayout();
                                if (!root.avatarPickerOpen && !root.sessionPickerOpen) hiddenInput.forceActiveFocus();
                            }
                        }
                    }

                    // Панель иконок питания и сессии через systemctl
                    Rectangle {
                        id: powerBar
                        anchors.verticalCenter: parent.verticalCenter
                        height: 42
                        width: powerRow.implicitWidth + 16
                        radius: 12
                        color: Qt.rgba(0.09, 0.09, 0.14, 0.88)
                        border.width: 1
                        border.color: root.hoveredPowerLabel.length > 0 ? root.hoveredPowerColor : root.mochaSurface1

                        Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }

                        Row {
                            id: powerRow
                            anchors.centerIn: parent
                            spacing: 8

                            Repeater {
                                model: [
                                    { "kind": "logout", "label": "Выход", "args": ["--user", "exit"], "accent": root.mochaLavender },
                                    { "kind": "sleep", "label": "Сон", "args": ["suspend"], "accent": root.mochaTeal },
                                    { "kind": "hibernate", "label": "Гибернация", "args": ["hibernate"], "accent": root.mochaMauve },
                                    { "kind": "reboot", "label": "Перезагрузка", "args": ["reboot"], "accent": root.mochaPeach },
                                    { "kind": "poweroff", "label": "Выключение", "args": ["poweroff"], "accent": root.mochaRed }
                                ]

                                delegate: Item {
                                    id: powerSlot
                                    width: 32
                                    height: 32

                                    readonly property bool activeHover: powerBtnArea.containsMouse

                                    Rectangle {
                                        id: powerBtnBg
                                        anchors.fill: parent
                                        radius: 9
                                        color: powerSlot.activeHover ? modelData.accent : root.mochaSurface0
                                        scale: powerSlot.activeHover ? 1.14 : 1.0
                                        transformOrigin: Item.Center

                                        Behavior on color { ColorAnimation { duration: 160; easing.type: Easing.OutCubic } }
                                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                                        Item {
                                            id: iconGlyph
                                            anchors.centerIn: parent
                                            width: 16
                                            height: 16

                                            readonly property color glyphColor: powerSlot.activeHover ? root.mochaBase : modelData.accent

                                            // 1. Выход из сессии
                                            Item {
                                                anchors.fill: parent
                                                visible: modelData.kind === "logout"

                                                Rectangle {
                                                    width: 9
                                                    height: 13
                                                    radius: 2
                                                    anchors.left: parent.left
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: "transparent"
                                                    border.width: 1.8
                                                    border.color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 7
                                                    height: 1.8
                                                    radius: 1
                                                    anchors.right: parent.right
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 5
                                                    height: 1.8
                                                    radius: 1
                                                    rotation: 42
                                                    transformOrigin: Item.Right
                                                    anchors.right: parent.right
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.verticalCenterOffset: -1
                                                    color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 5
                                                    height: 1.8
                                                    radius: 1
                                                    rotation: -42
                                                    transformOrigin: Item.Right
                                                    anchors.right: parent.right
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    anchors.verticalCenterOffset: 1
                                                    color: iconGlyph.glyphColor
                                                }
                                            }

                                            // 2. Сон
                                            Item {
                                                anchors.fill: parent
                                                visible: modelData.kind === "sleep"

                                                Rectangle {
                                                    width: 12
                                                    height: 12
                                                    radius: 6
                                                    anchors.centerIn: parent
                                                    color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 9
                                                    height: 9
                                                    radius: 4.5
                                                    x: 5
                                                    y: 1
                                                    color: powerBtnBg.color
                                                }
                                            }

                                            // 3. Гибернация
                                            Item {
                                                anchors.fill: parent
                                                visible: modelData.kind === "hibernate"

                                                Repeater {
                                                    model: [0, 60, 120]
                                                    delegate: Rectangle {
                                                        width: 13
                                                        height: 1.8
                                                        radius: 1
                                                        anchors.centerIn: parent
                                                        rotation: modelData
                                                        color: iconGlyph.glyphColor
                                                    }
                                                }
                                            }

                                            // 4. Перезагрузка
                                            Item {
                                                anchors.fill: parent
                                                visible: modelData.kind === "reboot"

                                                Rectangle {
                                                    width: 12
                                                    height: 12
                                                    radius: 6
                                                    anchors.centerIn: parent
                                                    color: "transparent"
                                                    border.width: 2
                                                    border.color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 5
                                                    height: 5
                                                    anchors.top: parent.top
                                                    anchors.right: parent.right
                                                    color: powerBtnBg.color
                                                }
                                                Rectangle {
                                                    width: 5
                                                    height: 1.8
                                                    radius: 1
                                                    rotation: 45
                                                    anchors.top: parent.top
                                                    anchors.right: parent.right
                                                    anchors.topMargin: 2
                                                    anchors.rightMargin: 1
                                                    color: iconGlyph.glyphColor
                                                }
                                            }

                                            // 5. Выключение
                                            Item {
                                                anchors.fill: parent
                                                visible: modelData.kind === "poweroff"

                                                Rectangle {
                                                    width: 12
                                                    height: 12
                                                    radius: 6
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    anchors.bottom: parent.bottom
                                                    anchors.bottomMargin: 1
                                                    color: "transparent"
                                                    border.width: 2
                                                    border.color: iconGlyph.glyphColor
                                                }
                                                Rectangle {
                                                    width: 6
                                                    height: 5
                                                    anchors.top: parent.top
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    color: powerBtnBg.color
                                                }
                                                Rectangle {
                                                    width: 2
                                                    height: 7
                                                    radius: 1
                                                    anchors.top: parent.top
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    color: iconGlyph.glyphColor
                                                }
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: powerBtnArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !root.isEnteringSession && !systemctlProcess.running
                                        cursorShape: Qt.PointingHandCursor
                                        onEntered: {
                                            root.hoveredPowerLabel = modelData.label;
                                            root.hoveredPowerColor = modelData.accent;
                                        }
                                        onExited: {
                                            if (root.hoveredPowerLabel === modelData.label) {
                                                root.hoveredPowerLabel = "";
                                            }
                                        }
                                        onClicked: {
                                            root.runSystemctlAction(modelData.args, modelData.label);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Крупные современные часы внизу экрана в стиле Catppuccin Mocha
                Rectangle {
                    id: bottomClockCard
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: clockContent.implicitWidth + 60
                    height: clockContent.implicitHeight + 30
                    radius: 22
                    color: Qt.rgba(0.09, 0.09, 0.14, 0.82)
                    border.width: 1
                    border.color: Qt.rgba(0.71, 0.75, 0.99, 0.24)

                    Row {
                        id: clockContent
                        anchors.centerIn: parent
                        spacing: 20

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.currentTimeText
                            color: root.mochaText
                            font.pixelSize: 44
                            font.bold: true
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1
                            height: 36
                            color: root.mochaSurface1
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.currentDateText
                            color: root.mochaSubtext0
                            font.pixelSize: 17
                        }
                    }
                }
            }

            // Анимация входа в Niri: направляющие полосы и раскрытие центрального свечения
            Item {
                id: niriTransitionLayer
                anchors.fill: parent
                visible: root.isEnteringSession

                // Горизонтальные направляющие полосы (в духе тайлинга Niri)
                Rectangle {
                    width: parent.width * (0.25 + screenRoot.railSpread * 0.75)
                    height: 2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -42
                    anchors.left: parent.left
                    color: root.mochaLavender
                    opacity: screenRoot.railSpread * (1.0 - screenRoot.portalProgress * 0.6)
                }

                Rectangle {
                    width: parent.width * (0.25 + screenRoot.railSpread * 0.75)
                    height: 2
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 42
                    anchors.right: parent.right
                    color: root.mochaMauve
                    opacity: screenRoot.railSpread * (1.0 - screenRoot.portalProgress * 0.6)
                }

                // Раскрывающийся световой контур входа в сессию
                Rectangle {
                    anchors.centerIn: parent
                    width: 140 + screenRoot.portalProgress * Math.max(parent.width, parent.height) * 1.2
                    height: 90 + screenRoot.portalProgress * Math.max(parent.width, parent.height) * 1.2
                    radius: 28 * (1.0 - screenRoot.portalProgress * 0.75)
                    color: "transparent"
                    border.width: 2
                    border.color: root.mochaTeal
                    opacity: Math.max(0.0, (1.0 - screenRoot.portalProgress) * 0.85)
                }

                // Метка запускаемой сессии по центру на этапе входа
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    opacity: Math.max(0.0, 1.0 - screenRoot.portalProgress * 1.4)
                    scale: 0.92 + screenRoot.portalProgress * 0.12

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.activeSession.name.toUpperCase()
                        color: root.mochaLavender
                        font.pixelSize: 20
                        font.bold: true
                        font.letterSpacing: 6
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 96
                        height: 2
                        radius: 1
                        color: root.mochaTeal
                    }
                }
            }

            // Финальный плавный уход в тон mochaMantle перед стартом сессии
            Rectangle {
                id: exitTransitionOverlay
                anchors.fill: parent
                color: root.mochaMantle
                opacity: screenRoot.portalProgress
                visible: opacity > 0.0
            }
        }
    }
}