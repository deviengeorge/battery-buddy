// Funny low-battery popup (Egyptian Arabic). Run: LEVEL=25|20|15|10|5|3 BUDDY_NAME=Sara quickshell -p popup.qml
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower

ShellRoot {
    id: root
    // any LEVEL maps to the nearest tier at or above it: 25, 20, 15, 10, 5, 3
    readonly property int lvl: parseInt(Quickshell.env("LEVEL")) || 20
    readonly property string level: [3, 5, 10, 15, 20, 25].find(t => lvl <= t) ?? 25
    readonly property int pct: Math.round(UPower.displayDevice.percentage * 100)
    // the name the battery calls you; set NAME in ~/.config/battery-buddy/config
    readonly property string who: Quickshell.env("BUDDY_NAME") || "صاحبي"
    function say(s) { return s.split("{name}").join(who) }
    // anim: bob (ms per half-cycle), sway, shake
    readonly property var cfg: ({
        "25": { img: "b25.svg", color: "#4fd1c5", dark: "#0f2e2c", anim: "bob", ms: 1100,
                tag: "لسه فيا نفس",
                title: "{name}… بقولك إيه",
                body: "أنا لسه كويس، بس بدأت أحس بدوخة خفيفة كده.\nخلّي الشاحن قريب مننا احتياطي، مش أكتر.",
                btn: "ماشي يا معلم" },
        "20": { img: "b20.svg", color: "#ffd166", dark: "#352b10", anim: "bob", ms: 700,
                tag: "تعبان شوية",
                title: "{name} يا حبيبي… أنا فصلت",
                body: "بقالي اليوم كله شغال عشانك ومحدش سألني أكلت ولا لأ.\nهات الشاحن بقى الله يكرمك.",
                btn: "حاضر يا عم، جايب الشاحن" },
        "15": { img: "b15.svg", color: "#ff8c42", dark: "#3a1f0c", anim: "sway", ms: 900,
                tag: "جعان",
                title: "{name} أنا جعااااان",
                body: "بطني بتصوصو ومفيش ولا فولت في البيت.\nهاتلي الشاحن وناكل لقمة سوا.",
                btn: "حاضر هأكّلك" },
        "10": { img: "b10.svg", color: "#ff6b9d", dark: "#3a1426", anim: "bob", ms: 380,
                tag: "بعيّط",
                title: "{name}… انت نسيتني؟",
                body: "عشرة في المية بس يا {name}.\nأنا مش زعلان… أنا بس هفصل وأنا زعلان.",
                btn: "متزعلش يا حبيبي" },
        "5":  { img: "b5.svg", color: "#ff3b3b", dark: "#3d1010", anim: "shake", ms: 0,
                tag: "حالة طوارئ",
                title: "{name}!!! الحقني يا {name}!!!",
                body: "أنا شايف النور في آخر النفق والموضوع مش هزار.\nدخّل الشاحن حالًا قبل ما أعملها!",
                btn: "خلاص خلاص متتخضش" },
        "3":  { img: "b3.svg", color: "#c77dff", dark: "#24123a", anim: "bob", ms: 1600,
                tag: "الوداع",
                title: "سلام يا {name}… كان نفسي أكمّل معاك",
                body: "سلّملي على الفايلات، واعمل Save بسرعة.\nأنا رايح عند الفيشة الكبيرة اللي فوق.",
                btn: "الله يرحمك يا بطارية" }
    })[level]

    // ponytail: closes itself the moment the charger goes in
    Connections {
        target: UPower
        function onOnBatteryChanged() { if (!UPower.onBattery) Qt.quit() }
    }

    PanelWindow {
        color: "transparent"
        implicitWidth: 820
        // grow with the text so long titles never push past the card edge
        implicitHeight: Math.max(330, textCol.implicitHeight + 2 * 40 + 24)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "battery-buddy"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            id: card
            anchors.fill: parent
            anchors.margins: 12
            radius: 30
            border.color: root.cfg.color
            border.width: 3
            clip: true
            focus: true
            Keys.onEscapePressed: Qt.quit()
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#181825" }
                GradientStop { position: 1; color: root.cfg.dark }
            }

            scale: 0.4
            opacity: 0
            Component.onCompleted: { scale = 1; opacity = 1 }
            Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutBack } }
            Behavior on opacity { NumberAnimation { duration: 250 } }

            // big faded % watermark behind everything
            Text {
                anchors { left: parent.left; bottom: parent.bottom; leftMargin: 20; bottomMargin: -40 }
                text: root.pct + "%"
                color: root.cfg.color
                opacity: 0.07
                font { family: "Cairo"; pixelSize: 210; weight: Font.Black }
            }

            // figure side (right, since Arabic reads right to left)
            Item {
                id: figBox
                width: 210
                anchors { right: parent.right; rightMargin: 28; top: parent.top; bottom: parent.bottom }

                Rectangle {   // pulsing glow
                    anchors.centerIn: parent
                    width: 190; height: 190; radius: 95
                    color: root.cfg.color
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.10; to: 0.28; duration: 900; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.28; to: 0.10; duration: 900; easing.type: Easing.InOutSine }
                    }
                }

                Image {
                    anchors.centerIn: parent
                    source: Qt.resolvedUrl(root.cfg.img)
                    sourceSize: Qt.size(165, 220)

                    SequentialAnimation on anchors.verticalCenterOffset {
                        running: root.cfg.anim === "bob"; loops: Animation.Infinite
                        NumberAnimation { from: 0; to: -14; duration: root.cfg.ms; easing.type: Easing.InOutQuad }
                        NumberAnimation { from: -14; to: 0; duration: root.cfg.ms; easing.type: Easing.InOutQuad }
                    }
                    SequentialAnimation on rotation {
                        running: root.cfg.anim === "sway"; loops: Animation.Infinite
                        NumberAnimation { from: -7; to: 7; duration: root.cfg.ms; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 7; to: -7; duration: root.cfg.ms; easing.type: Easing.InOutSine }
                    }
                    SequentialAnimation on rotation {
                        running: root.cfg.anim === "shake"; loops: Animation.Infinite
                        NumberAnimation { to: -9; duration: 60 }
                        NumberAnimation { to: 9; duration: 120 }
                        NumberAnimation { to: 0; duration: 60 }
                        PauseAnimation { duration: 350 }
                    }
                }
            }

            // text side
            Column {
                id: textCol
                anchors {
                    left: parent.left; right: figBox.left
                    leftMargin: 40; rightMargin: 32
                    verticalCenter: parent.verticalCenter
                }
                spacing: 0

                Row {   // tag pill + percentage pill, right-aligned
                    anchors.right: parent.right
                    layoutDirection: Qt.RightToLeft
                    spacing: 10
                    Rectangle {
                        width: tagText.implicitWidth + 28; height: 34; radius: 17
                        color: root.cfg.color
                        Text {
                            id: tagText
                            anchors.centerIn: parent
                            text: root.say(root.cfg.tag)
                            color: "#11111b"
                            font { family: "Cairo"; pixelSize: 16; weight: Font.Bold }
                        }
                    }
                    Rectangle {
                        width: pctText.implicitWidth + 28; height: 34; radius: 17
                        color: "transparent"
                        border { color: root.cfg.color; width: 2 }
                        Text {
                            id: pctText
                            anchors.centerIn: parent
                            text: "فاضل " + root.pct + "%"
                            color: root.cfg.color
                            font { family: "Cairo"; pixelSize: 16; weight: Font.Bold }
                        }
                    }
                }

                Item { width: 1; height: 14 }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.WordWrap
                    text: root.say(root.cfg.title)
                    lineHeight: 0.85
                    color: "#f5f5f7"
                    font { family: "Cairo"; pixelSize: 32; weight: Font.Black }
                }
                Item { width: 1; height: 6 }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.WordWrap
                    lineHeight: 0.9
                    text: root.say(root.cfg.body)
                    color: "#bac2de"
                    font { family: "Cairo"; pixelSize: 18 }
                }

                Item { width: 1; height: 20 }
                Rectangle {   // battery bar, drains from the right
                    width: parent.width; height: 10; radius: 5
                    color: "#313244"
                    Rectangle {
                        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
                        width: Math.max(parent.height, parent.width * root.pct / 100)
                        radius: 5
                        color: root.cfg.color
                    }
                }

                Item { width: 1; height: 22 }
                Rectangle {
                    anchors.right: parent.right
                    width: btnText.implicitWidth + 50
                    height: 48
                    radius: 24
                    color: mouse.containsMouse ? Qt.lighter(root.cfg.color, 1.2) : root.cfg.color
                    scale: mouse.pressed ? 0.94 : 1
                    Behavior on scale { NumberAnimation { duration: 90 } }
                    Text {
                        id: btnText
                        anchors.centerIn: parent
                        text: root.say(root.cfg.btn)
                        color: "#11111b"
                        font { family: "Cairo"; pixelSize: 18; weight: Font.Bold }
                    }
                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Qt.quit()
                    }
                }
            }
        }
    }
}
