# Calculator

Calculator with history and unit conversion. Part of [Leven OS](https://github.com/Leven-OS).

![Calculator](docs/screenshot.png)

## What it does
- Basic and scientific functions
- Unit conversion
- History of calculations

## Layout
| Folder | Contents |
|---|---|
| `qml/` | display, keyboard, history, units |
| `src/` | bridge to the calculation core |

Translations are in `translations/` folders; texts in code are English.

## Depends on
[design](https://github.com/Leven-OS/design) (elements and colours), [platform](https://github.com/Leven-OS/platform) (`math`).

## Install
Ubuntu 26.04. Download `leven-calculator` from [Releases](https://github.com/Leven-OS/calculator/releases) and `leven-design` from [design](https://github.com/Leven-OS/design/releases), then:

```bash
sudo apt install ./leven-design_*.deb ./leven-calculator_*.deb
```

Flatpak: yes: it needs no files and no system access.

```bash
flatpak install ./leven-calculator.flatpak
```

## Build and test
Ubuntu 26.04 with Qt 6 and KF6.

```bash
cmake -S . -B build -G Ninja && ninja -C build && ctest --test-dir build
```
The shared parts are downloaded from Leven-OS. To use local copies, add `-DPARTS=<folder with design and platform>`.
Click tests that need the whole system are in [leven](https://github.com/Leven-OS/leven).

## Before you change it
Look and behaviour: [9. Design language of the apps](https://github.com/Leven-OS/docs/blob/main/docs/specification/09-app-language.md). Shared elements belong to `design`, no private copies here.
The computing core lives in [platform](https://github.com/Leven-OS/platform) (`math/`), because the menu search uses it too.

Licence: GPL-3.0-or-later.
