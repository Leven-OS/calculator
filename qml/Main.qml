// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import CalculatorApp.Core

AppWindow {
    id: window
    title: qsTr("Calculator")
    defaults: Qt.size(360, 560)
    minimumWidth: 320; minimumHeight: 480
    visible: true

    property int mode: Math.max(0, Math.min(2, Calculations.option("mode", 0)))
    property bool degree: String(Calculations.option("degree", true)) === "true"
    property string category: Calculations.option("category", "len")
    property string isInput
    property string output
    property bool isHistoryOpen: false
    // Expression confirmed: a digit starts a new one, an operator continues with the result
    property bool done: false
    property var result: ({})
    property string error
    property int errorFrom: 0
    property int errorAfter: 0
    // Stashed text of the other mode: calculation and conversion each keep their own
    property string snoozed
    readonly property bool conversion: mode === 2
    readonly property bool isWide: width >= 640
    readonly property int calculationWidth: isWide ? Math.min(width - 280, 520) : width

    Component.onCompleted: { loadUnits(); display.expression.input.forceActiveFocus() }
    Timer { id: copied; interval: 1500 }

    function loadUnits() {
        if (!units.category[category]) category = "len"
        const possible = Calculations.units(category), v = units.defaults[category]
        const a = Calculations.option("z-" + category, v[0]), b = Calculations.option("na-" + category, v[1])
        isInput = possible.includes(a) ? a : v[0]; output = possible.includes(b) ? b : v[1]
    }
    function setUnit(forInput, code) {
        if (forInput) { if (code === output) output = isInput; isInput = code } else { if (code === isInput) isInput = output; output = code }
        Calculations.save("z-" + category, isInput); Calculations.save("na-" + category, output)
        compute()
    }
    function toggle(fresh) {
        isHistoryOpen = false
        if (fresh === mode) return
        const otherText = (fresh === 2) !== conversion
        mode = fresh
        Calculations.save("mode", fresh)
        if (otherText) { const t = display.expression.text; done = false; display.expression.apply(snoozed); snoozed = t }
        compute()
    }
    function evaluate() { return conversion ? Calculations.convert(display.expression.text, degree, category, isInput, output) : Calculations.evaluate(display.expression.text, degree) }
    // No errors while typing, an unfinished expression is not an error
    function compute() { error = ""; errorFrom = errorAfter = 0; const v = evaluate(); result = v.ok ? v : ({}) }
    function showError(v) { result = ({}); error = v.error; errorFrom = v.od; errorAfter = v.po }
    function confirm() {
        if (display.expression.text === "" || done) return
        if (conversion) {
            const v = evaluate()
            if (!v.ok) showError(v)
            else display.expression.apply(Calculations.evaluate(display.expression.text, degree).bare.replace("-", "−"))
            return
        }
        const v = Calculations.confirm(display.expression.text, degree)
        if (!v.ok) return showError(v)
        result = v; done = true
        display.expression.internal = true; display.expression.input.deselect(); display.expression.input.cursorPosition = display.expression.input.length; display.expression.internal = false
    }
    function resume(co) {
        if (!done) return
        done = false
        if (co === "erase") return
        const bare = result.bare.replace(/-/g, "−")
        // −5 squared must be 25, hence the parentheses
        const isPower = ["^", "²", "³", "!", "^(−1)"].includes(co)
        display.expression.apply(["+", "−", "-", "×", "*", "÷", "/", ":", "%", "mod"].includes(co) || isPower ? (isPower && bare.startsWith("−") ? "(" + bare + ")" : bare) : "")
    }
    function press(co) {
        display.expression.input.forceActiveFocus()
        if (co === "=") return confirm()
        if (co === "eraseEverything") { done = false; display.expression.apply(""); return compute() }
        resume(co)
        display.expression.press(co)
    }
    function insert() {
        const t = Calculations.fromClipboard()
        display.expression.input.forceActiveFocus()
        if (!t) return showError({ error: qsTr("There is no number in the clipboard to paste."), od: 0, po: 0 })
        if (done) { done = false; display.expression.apply("") }
        display.expression.insert(t)
    }
    function copyResult() { if (result.bare) { Calculations.toClipboard(result.bare); copied.restart() } }
    function use_it(record) {
        if (conversion) toggle(0)
        degree = record.degree
        Calculations.save("degree", degree)
        display.expression.apply(record.expression)
        error = ""; errorFrom = errorAfter = 0
        result = record; done = true
        isHistoryOpen = false
        display.expression.input.forceActiveFocus()
    }
    function key_cap(e) {
        const ctrl = e.modifiers & Qt.ControlModifier
        e.accepted = true
        if (e.key === Qt.Key_Escape) { if (isHistoryOpen) isHistoryOpen = false; else press("eraseEverything") }
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) press("=")
        else if (e.key === Qt.Key_Backspace && !ctrl) press("erase")
        else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) { const p = window.activeFocusItem.nextItemInFocusChain(e.key === Qt.Key_Tab); if (p) p.forceActiveFocus(Qt.TabFocusReason) }
        else if (e.key === Qt.Key_Menu || e.key === Qt.Key_F10 && e.modifiers & Qt.ShiftModifier) displayMenu(Tokens.space4, display.height - Tokens.space4)
        else if (e.matches(StandardKey.Paste)) insert()
        else if (e.matches(StandardKey.Copy) && display.expression.input.selectedText === "") copyResult()
        else if (e.text.length > 0 && e.text >= " " && e.text !== "\u007f" && !ctrl && !(e.modifiers & Qt.AltModifier)) press(e.text)
        else e.accepted = false
    }
    function displayMenu(x, y) {
        menu.entries = [
            { text: qsTr("Copy result"), hotkey: "Ctrl+C", is_off: !result.bare, action: () => copyResult() },
            { text: qsTr("Copy calculation"), is_off: display.expression.text === "", action: () => Calculations.toClipboard(display.expression.text) },
            { text: qsTr("Paste"), hotkey: "Ctrl+V", action: () => insert() }]
        menu.reveal(display, x, y, "")
    }

    Shortcut { sequences: ["Ctrl+Q", "Ctrl+W"]; onActivated: window.close() }
    Shortcut { sequence: "Ctrl+H"; onActivated: if (!window.isWide) window.isHistoryOpen = !window.isHistoryOpen }
    Shortcut { sequence: "Ctrl+1"; onActivated: window.toggle(0) }
    Shortcut { sequence: "Ctrl+2"; onActivated: window.toggle(1) }
    Shortcut { sequence: "Ctrl+3"; onActivated: window.toggle(2) }

    Units { id: units }

    Item {
        id: everything
        anchors.fill: parent
        Keys.onPressed: e => window.key_cap(e)

        ToolbarRow {
            id: toolRow
            Switching {
                anchors.verticalCenter: parent.verticalCenter
                options: [["0", qsTr("Basic")], ["1", qsTr("Scientific")], ["2", qsTr("Convert")]]; value: String(window.mode)
                onChosenCount: h => { window.toggle(Number(h)); display.expression.input.forceActiveFocus() }
            }
            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                PushButton {
                    visible: window.mode === 1
                    width: angles.width + 2 * Tokens.space2; height: Tokens.sizeControl
                    hintLabel: window.degree ? qsTr("Angles in degrees, switch to radians") : qsTr("Angles in radians, switch to degrees")
                    tooltip: true
                    onTapped: { window.degree = !window.degree; Calculations.save("degree", window.degree); window.done = false; window.compute() }
                    TextLabel { id: angles; anchors.centerIn: parent; color: Tokens.text2; // In a narrow window the word would stick to the tabs
                        text: window.width < 360 ? (window.degree ? "°" : "rad") : window.degree ? qsTr("Deg") : qsTr("Rad") }
                }
                IconButton {
                    visible: !window.isWide
                    character: "history"; hintLabel: qsTr("History"); chosen: window.isHistoryOpen
                    onTapped: window.isHistoryOpen = !window.isHistoryOpen
                }
            }
        }
        Display {
            id: display
            anchors { top: toolRow.bottom; bottom: keyboard.top; left: parent.left }
            width: window.calculationWidth
            conversion: window.conversion; result: window.result; error: window.error; done: window.done
            category: window.category; inputUnit: window.isInput; outputUnit: window.output
            copied: copied.running
            units: units
            errorFrom: window.errorFrom; errorAfter: window.errorAfter
            onChanged: { window.done = false; window.compute() }
            onShifted: window.done = false
            onKey_cap: e => window.key_cap(e)
            onCopy: window.copyResult()
            onSwap: window.setUnit(true, window.output)
            onMenu: (x, y) => window.displayMenu(x, y)
            onPickCategory: element => {
                menu.entries = Calculations.category().map(k => ({ text: units.category[k], isChecked: k === window.category,
                    action: () => { window.category = k; Calculations.save("category", k); window.loadUnits(); window.compute() } }))
                menu.reveal(element, 0, element.height + Tokens.space1, "")
            }
            onPickUnit: (element, isInput) => {
                menu.entries = Calculations.units(window.category).map(k => ({ text: units.names[k], hotkey: units.marker(k), action: () => window.setUnit(isInput, k) }))
                menu.reveal(element, 0, element.height + Tokens.space1, "")
            }
        }
        Keyboard {
            id: keyboard
            readonly property int minDisplay: window.mode === 1 ? 128 : 168
            anchors { bottom: parent.bottom; left: parent.left }
            width: window.calculationWidth
            height: Math.min(line_count * 72 + (line_count - 1) * space + 2 * Tokens.space2, parent.height - toolRow.height - minDisplay)
            enabled: !history.visible || window.isWide
            scientific: window.mode === 1
            onTapped: co => window.press(co)
        }
        History {
            id: history
            visible: window.isWide || window.isHistoryOpen
            anchors { right: parent.right; bottom: parent.bottom; top: window.isWide ? toolRow.bottom : display.bottom; left: window.isWide ? display.right : parent.left }
            onApply: record => window.use_it(record)
            onMenu: (element, x, y, order) => {
                const r = Calculations.history[order]
                menu.entries = [
                    { text: qsTr("Insert result"), action: () => { window.isHistoryOpen = false; if (window.done) display.expression.apply(""); display.expression.insert(r.bare.replace(/-/g, "−")) } },
                    { text: qsTr("Copy result"), action: () => Calculations.toClipboard(r.bare) },
                    { text: qsTr("Delete"), separated: true, action: () => Calculations.eraseRow(order) }]
                menu.reveal(element, x, y, "")
            }
        }
        KeyboardMenu { id: menu; onClosed: display.expression.input.forceActiveFocus() }
    }
}
