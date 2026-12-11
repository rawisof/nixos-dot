import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Io

ShellRoot {
    PanelWindow {
        id: launcherWindow

        readonly property string defaultTerminal: "ghostty"
        readonly property string homeDir: Quickshell.env("HOME") || ""
        readonly property string usageFilePath: homeDir + "/.local/share/quickshell/usage.json"

        implicitWidth: 540
        implicitHeight: 380

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        property var usageCounts: ({})
        property int usageRevision: 0

        FileView {
            id: usageFile
            path: launcherWindow.usageFilePath
            blockLoading: true
            printErrors: false

            onLoaded: {
                try {
                    const parsed = JSON.parse(usageFile.text());
                    if (parsed && typeof parsed === "object") {
                        launcherWindow.usageCounts = parsed;
                        launcherWindow.usageRevision += 1;
                    }
                } catch (e) {
                    launcherWindow.usageCounts = {};
                }
            }
        }

        Process {
            id: saveUsageProcess
        }

        function appKey(entry) {
            if (!entry) return "";
            return entry.id || entry.name || "";
        }

        function getUsage(entry) {
            const _ = launcherWindow.usageRevision;
            const key = appKey(entry);
            if (!key || !launcherWindow.usageCounts) return 0;
            return launcherWindow.usageCounts[key] || 0;
        }

        function recordUsage(entry) {
            const key = appKey(entry);
            if (!key) return;

            const next = Object.assign({}, launcherWindow.usageCounts);
            next[key] = (next[key] || 0) + 1;
            launcherWindow.usageCounts = next;
            launcherWindow.usageRevision += 1;

            const payload = JSON.stringify(next);
            saveUsageProcess.command = [
                "sh", "-c",
                'mkdir -p "$(dirname "$1")" && printf \'%s\' "$2" > "$1"',
                "--",
                launcherWindow.usageFilePath,
                payload
            ];
            saveUsageProcess.running = true;
        }

        function shellQuote(arg) {
            if (arg === null || arg === undefined) return "''";
            var s = String(arg);
            if (s.length === 0) return "''";
            return "'" + s.replace(/'/g, "'\\''") + "'";
        }

        ScriptModel {
            id: appsModel
            values: {
                const _rev = launcherWindow.usageRevision;
                const q = searchInput.text.trim().toLowerCase();

                return [...DesktopEntries.applications.values]
                    .filter(app => {
                        if (!app || !app.name || app.noDisplay) return false;
                        if (q.length === 0) return true;
                        const name = (app.name || "").toLowerCase();
                        const comment = (app.comment || "").toLowerCase();
                        const generic = (app.genericName || "").toLowerCase();
                        return name.includes(q) || comment.includes(q) || generic.includes(q);
                    })
                    .sort((a, b) => {
                        const countA = launcherWindow.getUsage(a);
                        const countB = launcherWindow.getUsage(b);
                        if (countB !== countA) return countB - countA;
                        return a.name.localeCompare(b.name);
                    });
            }
        }

        function launchApp(entry) {
            if (!entry) return;
            recordUsage(entry);

            if (entry.runInTerminal && entry.command && entry.command.length > 0) {
                const cmd = [launcherWindow.defaultTerminal, "-e", ...entry.command];
                const inner = cmd.map(a => launcherWindow.shellQuote(a)).join(" ");
                const cwd = (entry.workingDirectory && entry.workingDirectory.length > 0)
                    ? "cd " + launcherWindow.shellQuote(entry.workingDirectory) + " && "
                    : "";
                const detached = "setsid sh -c " + launcherWindow.shellQuote(cwd + inner)
                               + " </dev/null >/dev/null 2>&1 &";
                console.log("launchApp (terminal, detached):", inner);
                Quickshell.execDetached(["sh", "-c", detached]);
                Qt.quit();
                return;
            }

            var commandArr = entry.command || [];
            if (commandArr.length === 0) {
                console.log("launchApp: entry.command is empty for", entry.name);
                Qt.quit();
                return;
            }

            var cleanArgs = [];
            for (var i = 0; i < commandArr.length; i++) {
                var arg = commandArr[i];
                if (/^%[UuFfDdNnickvm]$/.test(arg)) continue;
                arg = arg.replace(/%[UuFfDdNnickvm]/g, "");
                if (arg.length > 0) cleanArgs.push(arg);
            }

            if (cleanArgs.length === 0) {
                console.log("launchApp: no args after placeholder removal for", entry.name);
                Qt.quit();
                return;
            }

            var shellCmd = cleanArgs.map(a => launcherWindow.shellQuote(a)).join(" ");

            if (entry.workingDirectory && entry.workingDirectory.length > 0) {
                shellCmd = "cd " + launcherWindow.shellQuote(entry.workingDirectory) + " && " + shellCmd;
            }

            var envPrefix = "env QT_QPA_PLATFORM=wayland "
                          + "ELECTRON_OZONE_PLATFORM_HINT=auto "
                          + "GDK_BACKEND=wayland ";

            var fullCmd = envPrefix + shellCmd;
            var innerScript = "(" + fullCmd + ") || (" + fullCmd + " --ozone-platform=wayland)";
            var detached = "setsid bash -c " + launcherWindow.shellQuote(innerScript)
                         + " </dev/null >/dev/null 2>&1 &";

            console.log("launchApp: detached ->", innerScript);
            Quickshell.execDetached(["sh", "-c", detached]);
            Qt.quit();
        }

        Shortcut {
            sequence: "Escape"
            onActivated: Qt.quit()
        }

        Shortcut {
            sequence: "q"
            enabled: searchInput.text.length === 0
            onActivated: Qt.quit()
        }

        Rectangle {
            id: mainCard
            anchors.fill: parent
            color: Theme.base
            radius: 14
            border.color: Theme.surface0
            border.width: 1

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                // Строка поиска
                Rectangle {
                    width: parent.width
                    height: 44
                    color: Theme.mantle
                    radius: 10
                    border.color: searchInput.activeFocus ? Theme.mauve : Theme.surface1
                    border.width: 1

                    Behavior on border.color {
                        ColorAnimation { duration: 120; easing.type: Easing.OutQuad }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "󰍉"
                            color: searchInput.activeFocus ? Theme.mauve : Theme.subtext0
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                        }

                        Item {
                            width: parent.width - 40
                            height: parent.height

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Запустить приложение..."
                                color: Theme.overlay0
                                font.family: Theme.fontUI
                                font.pixelSize: 14
                                visible: searchInput.text.length === 0
                            }

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.text
                                selectionColor: Theme.surface2
                                selectedTextColor: Theme.text
                                font.family: Theme.fontUI
                                font.pixelSize: 14
                                focus: true

                                onTextChanged: {
                                    resultsList.currentIndex = appsModel.values.length > 0 ? 0 : -1;
                                }

                                onAccepted: {
                                    if (resultsList.currentIndex >= 0 && resultsList.currentIndex < appsModel.values.length) {
                                        launcherWindow.launchApp(appsModel.values[resultsList.currentIndex]);
                                    }
                                }

                                Keys.onUpPressed: {
                                    if (resultsList.count > 0) {
                                        resultsList.currentIndex = resultsList.currentIndex > 0
                                            ? resultsList.currentIndex - 1
                                            : resultsList.count - 1;
                                    }
                                }

                                Keys.onDownPressed: {
                                    if (resultsList.count > 0) {
                                        resultsList.currentIndex = resultsList.currentIndex < resultsList.count - 1
                                            ? resultsList.currentIndex + 1
                                            : 0;
                                    }
                                }
                            }
                        }
                    }
                }

                // Список найденных приложений
                ListView {
                    id: resultsList
                    width: parent.width
                    height: parent.height - 54
                    clip: true
                    spacing: 4
                    model: appsModel
                    currentIndex: resultsList.count > 0 ? 0 : -1

                    highlightFollowsCurrentItem: true
                    highlightMoveDuration: 120
                    highlightMoveVelocity: -1

                    highlight: Rectangle {
                        width: resultsList.width
                        height: 46
                        radius: 8
                        color: Theme.surface0
                        border.color: Theme.mauve
                        border.width: 1
                    }

                    delegate: Item {
                        id: appItem
                        required property var modelData
                        required property int index

                        readonly property bool selected: resultsList.currentIndex === index
                        readonly property int runs: launcherWindow.getUsage(modelData)

                        width: resultsList.width
                        height: 46

                        Rectangle {
                            anchors.fill: parent
                            radius: 8
                            color: (!appItem.selected && itemMouse.containsMouse) ? Theme.mantle : "transparent"
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 12

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 26
                                height: 26
                                source: Quickshell.iconPath(appItem.modelData.icon, true)
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - (appItem.runs > 0 ? 86 : 48)
                                spacing: 1

                                Text {
                                    width: parent.width
                                    text: appItem.modelData.name
                                    color: appItem.selected ? Theme.mauve : Theme.text
                                    font.family: Theme.fontUI
                                    font.pixelSize: 14
                                    font.bold: appItem.selected
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: appItem.modelData.comment || appItem.modelData.genericName || ""
                                    color: Theme.subtext0
                                    font.family: Theme.fontUI
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    visible: text.length > 0
                                }
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: appItem.runs > 0
                                height: 20
                                width: runsLabel.implicitWidth + 12
                                radius: 6
                                color: Theme.surface1

                                Text {
                                    id: runsLabel
                                    anchors.centerIn: parent
                                    text: appItem.runs + "×"
                                    color: Theme.subtext1
                                    font.family: Theme.fontUI
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }

                        MouseArea {
                            id: itemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: resultsList.currentIndex = appItem.index
                            onClicked: launcherWindow.launchApp(appItem.modelData)
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Ничего не найдено"
                        color: Theme.overlay1
                        font.family: Theme.fontUI
                        font.pixelSize: 13
                        visible: resultsList.count === 0
                    }
                }
            }
        }
    }
}