// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design
import CalculatorApp.Core

Rectangle {
    id: history
    signal apply(var record)
    signal menu(Item element, real x, real y, int order)
    color: Tokens.backdrop
    // Clicks between rows must not fall through to the keypad
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
    Bar {
        id: headline
        width: parent.width; text: qsTr("History")
        IconButton {
            anchors { right: parent.right; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter }
            visible: list.count > 0
            character: "trash"; tint: Tokens.text2; hintLabel: qsTr("Clear history")
            onTapped: Calculations.eraseHistory()
        }
    }
    Column {
        visible: list.count === 0
        x: Tokens.space4; y: headline.height + Tokens.space4; width: parent.width - 2 * x; spacing: Tokens.space3
        TextLabel { width: parent.width; wrapMode: Text.WordWrap; text: Calculations.canRestore ? qsTr("The history is cleared.") : qsTr("Finished calculations will appear here.") }
        PushButton {
            visible: Calculations.canRestore
            width: undoButton.width + 2 * Tokens.space3; height: Tokens.sizeControl
            backdrop: Tokens.button; hintLabel: undoButton.text
            onTapped: Calculations.restoreHistory()
            TextLabel { id: undoButton; anchors.centerIn: parent; text: qsTr("Undo") }
        }
    }
    ListView {
        id: list
        // An empty list would swallow clicks on the undo button under it
        visible: count > 0
        anchors { left: parent.left; right: parent.right; top: headline.bottom; bottom: messageText.top }
        clip: true; boundsBehavior: Flickable.StopAtBounds
        model: Calculations.history
        delegate: Item {
            id: line
            required property var modelData
            required property int index
            width: list.width; height: 60
            PushButton {
                anchors { fill: parent; margins: Tokens.space1; bottomMargin: 0 }
                hintLabel: line.modelData.pretty + " = " + number.read_aloud
                onTapped: history.apply(line.modelData)
                onRightClick: (x, y) => history.menu(this, x, y, line.index)
                onActiveFocusChanged: if (activeFocus) list.positionViewAtIndex(line.index, ListView.Contain)
                TextLabel {
                    anchors { left: parent.left; right: parent.right; margins: Tokens.space3; top: parent.top; topMargin: Tokens.space2 }
                    horizontalAlignment: Text.AlignRight; elide: Text.ElideMiddle; styleName: "male"; text: line.modelData.pretty
                    font.features: ({ "tnum": 1 })
                }
                NumberText {
                    id: number
                    anchors { left: parent.left; right: parent.right; margins: Tokens.space3; bottom: parent.bottom; bottomMargin: Tokens.space1 }
                    height: 26
                    value: line.modelData; textFont: Tokens.fontHeading + 2; smallest: Tokens.fontSmall - 2; fontWeight: Tokens.weightStrong
                }
            }
        }
    }
    TextLabel {
        id: messageText
        visible: !Calculations.saved
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: visible ? Tokens.space4 : 0 }
        height: visible ? implicitHeight : 0
        wrapMode: Text.WordWrap; color: Tokens.error
        text: qsTr("The history could not be saved, it will be gone after closing. Check for free disk space.")
    }
}
