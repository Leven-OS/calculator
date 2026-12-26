// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import Design

PopupMenu {
    signal closed()
    z: 10
    onVisibleChanged: if (visible) Qt.callLater(offset, true); else closed()
}
