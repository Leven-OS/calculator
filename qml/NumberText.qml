// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

// Result: ≈ when rounded, raised exponent for huge numbers; long ones shrink to fit
Item {
    id: number
    property var value: ({})
    property int textFont: Tokens.fontDisplay
    property int smallest: Tokens.fontHeading
    property int fontWeight: Tokens.weightText
    property color tint: Tokens.text
    readonly property bool hasExponent: (value.exponent || "") !== ""
    readonly property real ratio: Math.min(1, width / Math.max(1, numberMetrics.advanceWidth + (hasExponent ? exponentMetrics.advanceWidth + 2 : 0) + (marker.visible ? markerMetrics.advanceWidth + Tokens.space2 : 0)))
    readonly property int extent: Math.max(smallest, Math.floor(textFont * ratio))
    readonly property string read_aloud: (value.text || "") + (hasExponent ? "^" + value.exponent : "")
    implicitHeight: textFont * 1.3
    clip: true
    TextMetrics { id: numberMetrics; font { family: text.font.family; pixelSize: number.textFont; weight: number.fontWeight; features: ({ "tnum": 1 }) } text: number.value.text || "" }
    TextMetrics { id: exponentMetrics; font { family: text.font.family; pixelSize: Math.round(number.textFont * 0.55); weight: number.fontWeight; features: ({ "tnum": 1 }) } text: number.value.exponent || "" }
    TextMetrics { id: markerMetrics; font { family: text.font.family; pixelSize: Math.round(number.textFont * 0.6) } text: "≈" }
    TextLabel {
        id: exponent
        visible: number.hasExponent
        anchors { right: parent.right; baseline: text.baseline; baselineOffset: -Math.round(number.extent * 0.4) }
        text: number.value.exponent || ""
        color: number.tint; font { pixelSize: Math.round(number.extent * 0.55); weight: number.fontWeight; features: ({ "tnum": 1 }) }
    }
    TextLabel {
        id: text
        anchors { right: number.hasExponent ? exponent.left : parent.right; rightMargin: number.hasExponent ? 2 : 0; verticalCenter: parent.verticalCenter }
        text: number.value.text || ""
        color: number.tint; font { pixelSize: number.extent; weight: number.fontWeight; features: ({ "tnum": 1 }) }
    }
    TextLabel {
        id: marker
        visible: number.value.approximate === true && text.text !== ""
        anchors { right: text.left; rightMargin: Tokens.space2; baseline: text.baseline }
        text: "≈"; color: Tokens.text2; font.pixelSize: Math.round(number.extent * 0.6)
        Accessible.ignored: true
    }
}
