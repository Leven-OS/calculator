// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "launches.h"
#include "calculations.h"

int main(int argc, char **argv)
{
    return runApp(argc, argv, "calculator", "CalculatorApp", [](QApplication &app, QQmlApplicationEngine &) {
        app.setApplicationVersion(QString::fromStdString(std::string(core::version())));
        qmlRegisterSingletonInstance("CalculatorApp.Core", 1, 0, "Calculations", new Calculations(&app));
    });
}
