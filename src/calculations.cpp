// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
#include "calculations.h"
#include <QClipboard>
#include <QGuiApplication>
#include <QLocale>
#include <QLoggingCategory>
#include <QStandardPaths>
#include <QSyntaxHighlighter>
#include <QTextDocument>

using namespace Qt::StringLiterals;
Q_LOGGING_CATEGORY(record, "leven.calculator", QtInfoMsg)

namespace {
// A lone surrogate would crash the bridge, toUtf8 replaces it with a question mark
struct Utf8 {
    explicit Utf8(const QString &s) : b(s.toUtf8()) {}
    operator rust::Str() const { return rust::Str(b.constData(), size_t(b.size())); }
    QByteArray b;
};
QString text(const rust::String &s) { return QString::fromUtf8(s.data(), qsizetype(s.size())); }
QStringList list(const rust::Vec<rust::String> &v)
{
    QStringList s;
    for (const auto &p : v)
        s << text(p);
    return s;
}
QString folder() { return QStandardPaths::writableLocation(QStandardPaths::StateLocation); }

class Colorizer : public QSyntaxHighlighter
{
public:
    using QSyntaxHighlighter::QSyntaxHighlighter;
    QColor operators, error;
    int od = 0, po = 0;
protected:
    void highlightBlock(const QString &line) override
    {
        const auto design = core::design(Utf8(line));
        const qreal textFont = document()->defaultFont().pixelSize();
        for (int i = 0; i < int(std::min<qsizetype>(line.size(), qsizetype(design.size()))); ++i) {
            const int kind = design[size_t(i)];
            QTextCharFormat f;
            if (i >= od && i < po)
                f.setForeground(error);
            else if (kind & 3)
                f.setForeground(operators);
            if (kind & 12) {
                f.setFontLetterSpacingType(QFont::AbsoluteSpacing);
                f.setFontLetterSpacing(textFont * (kind & 8 ? 0.26 : 0.2));
            }
            setFormat(i, 1, f);
        }
    }
};
}

Calculations::Calculations(QObject *parent)
    : QObject(parent)
    , m_comma(QLocale().decimalPoint() == u","_s ? u","_s : u"."_s)
    , m_core(core::core(Utf8(folder()), uint8_t(m_comma.at(0).toLatin1())))
    , m_options(folder() + u"/options.ini"_s, QSettings::IniFormat)
{
}

QVariantMap Calculations::ven(const core::Outcome &v) const
{
    return {{u"ok"_s, v.error == core::Failure::NoneX}, {u"error"_s, reason(v.error)}, {u"od"_s, int(v.od)}, {u"po"_s, int(v.po)},
        {u"text"_s, text(v.text)}, {u"exponent"_s, text(v.exponent)}, {u"bare"_s, text(v.bare)}, {u"approximate"_s, v.approximate}};
}
QVariantMap Calculations::evaluate(const QString &expression, bool degree) const { return ven(m_core->evaluate(Utf8(expression), degree)); }
QVariantMap Calculations::confirm(const QString &expression, bool degree)
{
    const auto v = ven(m_core->confirm(Utf8(expression), degree));
    Q_EMIT historyChanged();
    return v;
}
QVariantMap Calculations::convert(const QString &expression, bool degree, const QString &category, const QString &z, const QString &na) const
{
    return ven(m_core->convert(Utf8(expression), degree, Utf8(category), Utf8(z), Utf8(na)));
}
QVariantMap Calculations::keystroke(const QString &expression, int od, int po, const QString &key_cap) const
{
    const auto u = m_core->keystroke(Utf8(expression), size_t(std::max(0, od)), size_t(std::max(0, po)), Utf8(key_cap));
    return {{u"od"_s, int(u.od)}, {u"po"_s, int(u.po)}, {u"to_insert"_s, text(u.to_insert)}};
}

QVariantList Calculations::history() const
{
    QVariantList s;
    for (const auto &r : m_core->history())
        s << QVariantMap{{u"expression"_s, text(r.expression)}, {u"pretty"_s, text(r.pretty)}, {u"text"_s, text(r.text)}, {u"exponent"_s, text(r.exponent)},
            {u"bare"_s, text(r.bare)}, {u"approximate"_s, r.approximate}, {u"degree"_s, r.degree}};
    return s;
}
void Calculations::eraseRow(int order)
{
    if (order >= 0)
        m_core->erase_row(size_t(order));
    Q_EMIT historyChanged();
}
void Calculations::eraseHistory()
{
    m_core->erase_history();
    Q_EMIT historyChanged();
}
void Calculations::restoreHistory()
{
    m_core->restore_history();
    Q_EMIT historyChanged();
}

QStringList Calculations::category() const { return list(core::category()); }
QStringList Calculations::units(const QString &category) const { return list(core::units(Utf8(category))); }
QString Calculations::fromClipboard() const { return text(m_core->pasted(Utf8(QGuiApplication::clipboard()->text().left(2000)))); }
void Calculations::toClipboard(const QString &text) const
{
    QGuiApplication::clipboard()->setText(text);
    qCDebug(record).noquote() << "clipboard" << text;
}
void Calculations::logDisplay(const QString &display) const { qCDebug(record).noquote() << "display" << display; }

void Calculations::colorize(QQuickTextDocument *doc, const QColor &operators, const QColor &error, int od, int po) const
{
    auto *d = doc ? doc->textDocument() : nullptr;
    if (!d)
        return;
    auto *b = static_cast<Colorizer *>(d->findChild<QObject *>(u"colorizer"_s, Qt::FindDirectChildrenOnly));
    if (!b) {
        b = new Colorizer(d);
        b->setObjectName(u"colorizer"_s);
    } else if (b->operators == operators && b->error == error && b->od == od && b->po == po) {
        return;
    }
    b->operators = operators;
    b->error = error;
    b->od = od;
    b->po = po;
    b->rehighlight();
}

QString Calculations::reason(core::Failure error) const
{
    using C = core::Failure;
    switch (error) {
    case C::Unfinished: return tr("The calculation is not finished, something is missing at the end.");
    case C::MissingNumber: return tr("A number is missing here.");
    case C::MissingOperator: return tr("A sign such as + or × is missing here.");
    case C::MissingBracket: return tr("Put the value after the function in parentheses.");
    case C::ExtraBracket: return tr("This closing parenthesis has no opening one.");
    case C::UnknownOnes: return tr("This is not something to calculate with.");
    case C::TwoCommas: return tr("A number can have only one decimal mark.");
    case C::LongText: return tr("The calculation is too long. Split it into parts.");
    case C::DivisionByZero: return tr("It is not possible to divide by zero.");
    case C::RootOfNegative: return tr("A negative number has no square root.");
    case C::PowerOfNegative: return tr("A negative number can only be raised to a whole power.");
    case C::Logarithm: return tr("Logarithms work only for numbers greater than zero.");
    case C::Arc: return tr("Only numbers from −1 to 1 work here.");
    case C::Tangent: return tr("The tangent has no value for this angle.");
    case C::LargeAngle: return tr("This angle is too large to calculate precisely.");
    case C::Factorial: return tr("Factorials work only for whole numbers from 0 to 5000.");
    case C::TooLarge: return tr("The result is too large.");
    case C::TooSmall: return tr("The result is too close to zero.");
    case C::AbsoluteZero: return tr("Nothing can be colder than absolute zero.");
    default: return {};
    }
}
