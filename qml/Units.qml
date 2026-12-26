// SPDX-FileCopyrightText: 2026 Leven OS contributors
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick

// Unit names and symbols; ratios are in the core
QtObject {
    readonly property var category: ({
        len: qsTr("Length"), mass: qsTr("Weight"), temperature: qsTr("Temperature"), volume: qsTr("Volume"),
        area: qsTr("Area"), speed: qsTr("Speed"), time: qsTr("Time"), data: qsTr("Data") })
    readonly property var defaults: ({
        len: ["km", "mi"], mass: ["kg", "lb"], temperature: ["C", "F"], volume: ["l", "gal"],
        area: ["m2", "ha"], speed: ["kmh", "mph"], time: ["h", "min"], data: ["GB", "GiB"] })
    readonly property var names: ({
        mm: qsTr("Millimetre"), cm: qsTr("Centimetre"), dm: qsTr("Decimetre"), m: qsTr("Metre"), km: qsTr("Kilometre"), in: qsTr("Inch"), ft: qsTr("Foot"), yd: qsTr("Yard"), mi: qsTr("Mile"), nmi: qsTr("Nautical mile"),
        mg: qsTr("Milligram"), g: qsTr("Gram"), dkg: qsTr("Decagram"), kg: qsTr("Kilogram"), q: qsTr("Quintal"), t: qsTr("Tonne"), oz: qsTr("Ounce"), lb: qsTr("Pound"), st: qsTr("Stone"), ct: qsTr("Carat"),
        C: qsTr("Celsius"), F: qsTr("Fahrenheit"), K: qsTr("Kelvin"),
        ml: qsTr("Millilitre"), cl: qsTr("Centilitre"), dl: qsTr("Decilitre"), l: qsTr("Litre"), hl: qsTr("Hectolitre"), m3: qsTr("Cubic metre"), floz: qsTr("Fluid ounce (US)"), cup: qsTr("Cup (US)"), pt: qsTr("Pint (US)"), gal: qsTr("Gallon (US)"),
        mm2: qsTr("Square millimetre"), cm2: qsTr("Square centimetre"), m2: qsTr("Square metre"), ar: qsTr("Are"), ha: qsTr("Hectare"), km2: qsTr("Square kilometre"), in2: qsTr("Square inch"), ft2: qsTr("Square foot"), ac: qsTr("Acre"), mi2: qsTr("Square mile"),
        ms: qsTr("Metre per second"), kmh: qsTr("Kilometre per hour"), mph: qsTr("Mile per hour"), kn: qsTr("Knot"), fts: qsTr("Foot per second"),
        us: qsTr("Microsecond"), mss: qsTr("Millisecond"), s: qsTr("Second"), min: qsTr("Minute"), h: qsTr("Hour"), d: qsTr("Day"), week: qsTr("Week"), year: qsTr("Year (365 days)"),
        bit: qsTr("Bit"), B: qsTr("Byte"), kB: qsTr("Kilobyte"), MB: qsTr("Megabyte"), GB: qsTr("Gigabyte"), TB: qsTr("Terabyte"), KiB: qsTr("Kibibyte"), MiB: qsTr("Mebibyte"), GiB: qsTr("Gibibyte"), TiB: qsTr("Tebibyte") })
    readonly property var markers: ({
        C: "°C", F: "°F", m3: "m³", floz: "fl oz", mm2: "mm²", cm2: "cm²", m2: "m²", ar: "a", km2: "km²", in2: "in²", ft2: "ft²", mi2: "mi²",
        ms: "m/s", kmh: "km/h", fts: "ft/s", us: "µs", mss: "ms", week: qsTr("wk"), year: qsTr("yr"), bit: "b" })
    function marker(code) { return markers[code] || code }
}
