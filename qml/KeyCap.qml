// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// One key: digits are emphasized, others muted, only "=" is filled
PushButton {
    id: key_cap
    property string textLabel
    // Raised suffix: x^y, a^3
    property string upper
    property string character
    property bool digit: false
    property bool word: false
    readonly property color tint: main ? Tokens.fillText : Tokens.text
    hintLabel: textLabel
    corner: Tokens.radiusM
    backdrop: digit ? Tokens.button : Tokens.card
    Row {
        anchors.centerIn: parent
        visible: key_cap.character === ""
        TextLabel {
            id: mainLabel
            text: key_cap.textLabel; color: key_cap.tint
            font { pixelSize: key_cap.word ? Tokens.fontHeading : Tokens.fontLarge; weight: key_cap.digit ? Tokens.weightLarge : Tokens.weightText; features: ({ "tnum": 1 }) }
        }
        TextLabel { visible: text !== ""; text: key_cap.upper; color: key_cap.tint; font { pixelSize: Tokens.fontSmall - 2 } y: -2 }
    }
    Character { anchors.centerIn: parent; visible: key_cap.character !== ""; name: key_cap.character; tint: key_cap.tint }
}
