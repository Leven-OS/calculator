# SPDX-FileCopyrightText: 2026 Project authors
# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.24)
project(calculator VERSION 26.12.6 LANGUAGES C CXX)
if(PROJECT_IS_TOP_LEVEL)
    set(PLATFORM_CASTI "math")
    include(cmake/parts.cmake)
    parts(platform design)
    enable_testing()
endif()

# SPDX-FileCopyrightText: 2026 Leven OS contributors
# SPDX-License-Identifier: GPL-3.0-or-later
apps(calculator CalculatorApp
    FILES src/main.cpp src/calculations.cpp src/calculations.h
    QML qml/Main.qml qml/Display.qml qml/Expression.qml qml/NumberText.qml qml/Keyboard.qml qml/KeyCap.qml qml/History.qml qml/KeyboardMenu.qml qml/UnitSelection.qml qml/Units.qml
    LIBRARIES )
