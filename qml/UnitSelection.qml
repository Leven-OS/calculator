// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

PushButton {
    id: selection
    property string textLabel
    width: 80; height: Tokens.sizeControl
    backdrop: Tokens.button
    TextLabel { anchors { left: parent.left; leftMargin: Tokens.space3; right: arrow.left; verticalCenter: parent.verticalCenter } text: selection.textLabel; elide: Text.ElideRight }
    Character { id: arrow; anchors { right: parent.right; rightMargin: Tokens.space2; verticalCenter: parent.verticalCenter } name: "down"; extent: 14; tint: Tokens.text2 }
}
