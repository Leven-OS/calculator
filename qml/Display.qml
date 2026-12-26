// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import CalculatorApp.Core

Rectangle {
    id: display
    property alias expression: expression
    property alias errorFrom: expression.errorFrom
    property alias errorAfter: expression.errorAfter
    signal changed()
    signal shifted()
    signal key_cap(var calendarEvent)
    property bool conversion: false
    property var result: ({})
    property string error
    property bool done: false
    property string category
    property string inputUnit
    property string outputUnit
    property bool copied: false
    property Units units
    signal copy()
    signal swap()
    signal pickCategory(Item element)
    signal pickUnit(Item element, bool isInput)
    signal menu(real x, real y)
    readonly property int margin: Tokens.space4
    color: "transparent"
    readonly property string shown: expression.text + " → " + (error || (result.approximate ? "≈" : "") + number.read_aloud)
    onShownChanged: Calculations.logDisplay(shown)

    // Right button only, left belongs to the expression
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton; onClicked: expression.input.forceActiveFocus() }

    Item {
        id: topPart
        visible: display.conversion
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: Tokens.space2 }
        height: Tokens.sizeControl
        UnitSelection {
            width: 148; textLabel: display.units.category[display.category] || ""
            hintLabel: qsTr("Quantity: %1").arg(textLabel)
            onTapped: display.pickCategory(this)
        }
        IconButton { anchors.right: parent.right; character: "swap"; hintLabel: qsTr("Swap units"); onTapped: display.swap() }
    }
    UnitSelection {
        id: unitFrom
        visible: display.conversion
        x: Tokens.space2; anchors.verticalCenter: expression.verticalCenter
        textLabel: display.units.marker(display.inputUnit)
        hintLabel: qsTr("From: %1").arg(display.units.names[display.inputUnit] || "")
        onTapped: display.pickUnit(this, true)
    }
    Expression {
        id: expression
        onChanged: display.changed()
        onShifted: display.shifted()
        onKey_cap: e => display.key_cap(e)
        anchors { left: parent.left; right: parent.right; bottom: below.top; leftMargin: display.conversion ? unitFrom.width + 2 * Tokens.space2 : display.margin; rightMargin: display.margin }
        height: Tokens.sizeTargetTouch
        tint: display.done ? Tokens.text2 : Tokens.text
    }
    Item {
        id: below
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; bottomMargin: Tokens.space2 }
        height: 52
        UnitSelection {
            id: unitTo
            visible: display.conversion
            x: Tokens.space2; anchors.verticalCenter: parent.verticalCenter
            textLabel: display.units.marker(display.outputUnit)
            hintLabel: qsTr("To: %1").arg(display.units.names[display.outputUnit] || "")
            onTapped: display.pickUnit(this, false)
        }
        IconButton {
            id: duplicate
            x: display.conversion ? unitTo.x + unitTo.width + Tokens.space1 : Tokens.space2
            anchors.verticalCenter: parent.verticalCenter
            visible: display.error === "" && !!display.result.bare
            character: display.copied ? "" : "copy"; tint: Tokens.text2
            hintLabel: display.copied ? qsTr("Copied") : qsTr("Copy result")
            onTapped: display.copy()
            Character { visible: display.copied; anchors.centerIn: parent; name: "checkmark"; extent: 18; tint: Tokens.accent }
        }
        NumberText {
            id: number
            visible: display.error === ""
            anchors { left: duplicate.right; leftMargin: Tokens.space1; right: parent.right; rightMargin: display.margin; top: parent.top; bottom: parent.bottom }
            value: display.result
            textFont: display.conversion ? Tokens.fontLarge : Tokens.fontDisplay
            fontWeight: display.done ? Tokens.weightDisplay : Tokens.weightText
            tint: display.done || display.conversion ? Tokens.text : Tokens.text2
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Result: %1").arg(read_aloud)
        }
        TextLabel {
            visible: display.error !== ""
            anchors { left: display.conversion ? unitTo.right : parent.left; leftMargin: display.conversion ? Tokens.space2 : display.margin; right: parent.right; rightMargin: display.margin; verticalCenter: parent.verticalCenter }
            text: display.error; color: Tokens.error; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignRight
            Accessible.role: Accessible.AlertMessage
            Accessible.name: text
        }
    }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.RightButton; onPressed: m => display.menu(m.x, m.y) }
}
