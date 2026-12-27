// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import CalculatorApp.Core

// One-line editable expression; thousands and operator spaces are visual only
Flickable {
    id: scroll
    property alias text: input.text
    property alias input: input
    property int errorFrom: 0
    property int errorAfter: 0
    property color tint: Tokens.text
    // The change is made by the program, not by the user moving the cursor
    property bool internal: false
    signal shifted()
    signal changed()
    property string lastOne
    signal key_cap(var calendarEvent)
    function apply(fresh) { internal = true; input.selectAll(); input.remove(0, input.length); input.insert(0, fresh); input.cursorPosition = input.length; internal = false }
    function press(co) {
        const u = Calculations.keystroke(input.text, input.selectionStart, input.selectionEnd, co)
        internal = true
        input.deselect()
        if (u.po > u.od) input.remove(u.od, u.po)
        if (u.to_insert) input.insert(u.od, u.to_insert)
        input.cursorPosition = u.od + u.to_insert.length
        internal = false
    }
    function insert(co) {
        const od = input.selectionStart
        internal = true
        input.remove(od, input.selectionEnd)
        input.insert(od, co)
        input.cursorPosition = od + co.length
        internal = false
    }
    function revealCursor() {
        const r = input.cursorRectangle
        if (r.x < contentX) contentX = Math.max(0, r.x - Tokens.space4)
        else if (r.x + 2 > contentX + width) contentX = Math.min(contentWidth - width, r.x + 2 + Tokens.space4)
        contentX = Math.max(0, Math.min(contentX, contentWidth - width))
    }
    clip: true
    interactive: false
    contentWidth: Math.max(width, input.implicitWidth); contentHeight: height
    onWidthChanged: Qt.callLater(revealCursor)
    onContentWidthChanged: Qt.callLater(revealCursor)
    function colorize() { Calculations.colorize(input.textDocument, Tokens.text2, Tokens.error, errorFrom, errorAfter) }
    readonly property string colors: Tokens.text2 + Tokens.error + errorFrom + "," + errorAfter
    onColorsChanged: colorize()
    Component.onCompleted: colorize()
    TextEdit {
        id: input
        width: scroll.contentWidth
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: TextEdit.AlignRight
        wrapMode: TextEdit.NoWrap
        textFormat: TextEdit.PlainText
        color: scroll.tint; selectionColor: Tokens.fill; selectedTextColor: Tokens.fillText
        font { pixelSize: Tokens.fontLarge; weight: Tokens.weightText; features: ({ "tnum": 1 }) }
        selectByMouse: true; activeFocusOnTab: true; focus: true
        inputMethodHints: Qt.ImhPreferNumbers
        Keys.onPressed: e => scroll.key_cap(e)
        Accessible.role: Accessible.EditableText
        Accessible.name: qsTr("Calculation")
        onCursorRectangleChanged: Qt.callLater(scroll.revealCursor)
        onCursorPositionChanged: if (!scroll.internal) scroll.shifted()
        // Middle click pastes past our cleanup
        onTextChanged: {
            if (/[\n\t\u2028\u2029]/.test(text)) return scroll.apply(text.replace(/[\n\t\u2028\u2029]/g, ""))
            // Recoloring also signals a change; without this it would clear a just shown error
            if (text === scroll.lastOne) return
            scroll.lastOne = text
            scroll.changed()
        }
    }
}
