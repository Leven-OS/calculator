// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import CalculatorApp.Core

Item {
    id: keyboard
    property bool scientific: false
    signal tapped(string co)
    readonly property int column_count: scientific ? 5 : 4
    readonly property int line_count: scientific ? 8 : 5
    readonly property int space: Tokens.space1
    readonly property int keyWidth: Math.floor((width - 2 * Tokens.space2 - (column_count - 1) * space) / column_count)
    readonly property int keyHeight: Math.floor((height - 2 * Tokens.space2 - (line_count - 1) * space) / line_count)
    // [sent value, label, screen reader and tooltip text, raised suffix]
    readonly property var common: [
        ["eraseEverything", "C", qsTr("Clear")], ["()", "( )", qsTr("Parenthesis")], ["%", "%", qsTr("Percent")], ["÷", "÷", qsTr("Divide")],
        "7", "8", "9", ["×", "×", qsTr("Multiply")],
        "4", "5", "6", ["−", "−", qsTr("Subtract")],
        "1", "2", "3", ["+", "+", qsTr("Add")],
        "0", [",", Calculations.comma, qsTr("Decimal mark")], ["erase", "", qsTr("Delete last")], ["=", "=", qsTr("Calculate")]]
    readonly property var scientificKeys: [
        ["sin(", "sin", qsTr("Sine")], ["cos(", "cos", qsTr("Cosine")], [qsTr("tan") + "(", qsTr("tan"), qsTr("Tangent")], ["ln(", "ln", qsTr("Natural logarithm")], ["log(", "log", qsTr("Decimal logarithm")],
        ["asin(", "asin", qsTr("Angle from sine")], ["acos(", "acos", qsTr("Angle from cosine")], [qsTr("atan") + "(", qsTr("atan"), qsTr("Angle from tangent")], ["π", "π", qsTr("Pi")], ["e", "e", qsTr("Euler's number")],
        ["²", "x", qsTr("Squared"), "2"], ["^", "x", qsTr("Power"), "y"], ["√", "√", qsTr("Square root")], ["∛", "∛", qsTr("Cube root")], ["!", "n!", qsTr("Factorial")],
        ["(", "(", qsTr("Opening parenthesis")], [")", ")", qsTr("Closing parenthesis")], ["abs(", "|x|", qsTr("Absolute value")], ["^(−1)", "1/x", qsTr("One divided by x")], ["mod", "mod", qsTr("Remainder after division")],
        "7", "8", "9", ["erase", "", qsTr("Delete last")], ["eraseEverything", "C", qsTr("Clear")],
        "4", "5", "6", ["×", "×", qsTr("Multiply")], ["÷", "÷", qsTr("Divide")],
        "1", "2", "3", ["+", "+", qsTr("Add")], ["−", "−", qsTr("Subtract")],
        "0", [",", Calculations.comma, qsTr("Decimal mark")], ["E", "×10", qsTr("Times ten to the power"), "n"], ["%", "%", qsTr("Percent")], ["=", "=", qsTr("Calculate")]]
    Grid {
        anchors.centerIn: parent
        columns: keyboard.column_count; spacing: keyboard.space
        Repeater {
            model: keyboard.scientific ? keyboard.scientificKeys : keyboard.common
            delegate: KeyCap {
                required property var modelData
                readonly property bool isSimple: typeof modelData === "string"
                readonly property string co: isSimple ? modelData : modelData[0]
                width: keyboard.keyWidth; height: keyboard.keyHeight
                textLabel: isSimple ? modelData : modelData[1]
                upper: isSimple ? "" : modelData[3] || ""
                hintLabel: isSimple ? modelData : modelData[2]
                tooltip: word || upper !== "" || character !== ""
                digit: isSimple || co === ","
                word: upper !== "" || /[a-z|]/.test(textLabel) && textLabel !== "e"
                character: co === "erase" ? "eraseAfter" : ""
                main: co === "="
                onTapped: keyboard.tapped(co)
            }
        }
    }
}
