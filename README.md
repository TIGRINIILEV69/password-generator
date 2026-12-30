<p align="center">
  <img src="assets/icon.svg" width="64" alt="">
</p>
<h1 align="center">Vanguard</h1>
<p align="center">An offline password generator for Linux. No accounts, no password history.</p>

<p align="center"><img src="assets/preview.png" width="496" alt="Vanguard showing a 20-character example with 130 bits and 2.59 × 10³⁹ combinations"></p>

## Get started

With GNU Make, a C++17 compiler and Qt 6.6+ installed, run `make run`. On Arch Linux and CachyOS, the Qt packages are `qt6-base`, `qt6-declarative` and `qt6-svg`.

Use `make install` to add Vanguard to your desktop and app menu. If you already have the Linux archive, extract it and run `./vanguard` or `./install.sh`.

## Generate passwords

Choose 4–128 characters and up to 50 passwords. Each password includes every selected character group. Copy one row or the whole batch.

**Exceptional · 130 bits · 2.59 × 10³⁹ combinations** is the default rating. The count shows how many passwords match your settings. The meter has ten levels, from Critical to Exceptional.

| Shortcut | Action |
| --- | --- |
| `Ctrl+R` | Regenerate |
| `Ctrl+C` | Copy password or batch |
| `Ctrl+H` | Hide or reveal |
| `Ctrl+,` | Open settings |

Vanguard uses Linux system randomness and clears its clipboard entry after 30 seconds by default. Clipboard managers may keep a copy.

Run `make test` to check the app or `make package` to build the Linux archive.
