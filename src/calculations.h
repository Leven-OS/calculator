// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once
#include "leven-calculator-core/src/lib.rs.h"
#include <QColor>
#include <QObject>
#include <QQuickTextDocument>
#include <QSettings>
#include <QVariant>

// Bridge between the Rust core and QML, plus clipboard, saved options and error texts
class Calculations : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString comma READ comma CONSTANT)
    Q_PROPERTY(QVariantList history READ history NOTIFY historyChanged)
    Q_PROPERTY(bool canRestore READ canRestore NOTIFY historyChanged)
    Q_PROPERTY(bool saved READ saved NOTIFY historyChanged)
public:
    explicit Calculations(QObject *parent = nullptr);
    QString comma() const { return m_comma; }
    QVariantList history() const;
    bool canRestore() const { return m_core->can_restore(); }
    bool saved() const { return m_core->saved(); }

    // Returns ok, error, od, po, text, exponent, bare, approximate
    Q_INVOKABLE QVariantMap evaluate(const QString &expression, bool degree) const;
    Q_INVOKABLE QVariantMap confirm(const QString &expression, bool degree);
    Q_INVOKABLE QVariantMap convert(const QString &expression, bool degree, const QString &category, const QString &z, const QString &na) const;
    // What a key should change in the expression: od, po, to_insert
    Q_INVOKABLE QVariantMap keystroke(const QString &expression, int od, int po, const QString &key_cap) const;
    Q_INVOKABLE void eraseRow(int order);
    Q_INVOKABLE void eraseHistory();
    Q_INVOKABLE void restoreHistory();
    Q_INVOKABLE QStringList category() const;
    Q_INVOKABLE QStringList units(const QString &category) const;
    Q_INVOKABLE QString fromClipboard() const;
    Q_INVOKABLE void toClipboard(const QString &text) const;
    Q_INVOKABLE QVariant option(const QString &key, const QVariant &defaults) const { return m_options.value(key, defaults); }
    Q_INVOKABLE void save(const QString &key, const QVariant &value) { m_options.setValue(key, value); }
    // Mutes operators, separates thousands and marks the error; text stays without spaces
    Q_INVOKABLE void colorize(QQuickTextDocument *doc, const QColor &operators, const QColor &error, int od, int po) const;
    // Display content, only for the test log (leven.calculator.debug)
    Q_INVOKABLE void logDisplay(const QString &display) const;
Q_SIGNALS:
    void historyChanged();
private:
    QVariantMap ven(const core::Outcome &v) const;
    QString reason(core::Failure error) const;
    QString m_comma;
    rust::Box<core::Core> m_core;
    QSettings m_options;
};
