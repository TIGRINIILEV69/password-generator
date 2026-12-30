<h1 align="center">Vanguard</h1>
<p align="center">Generate passwords offline on Windows and Linux. No account or password history.</p>
<p align="center">
  <a href="https://github.com/TIGRINIILEV69/password-generator/releases/latest/download/Vanguard-Setup-x64.exe"><strong>Windows installer</strong></a> ·
  <a href="https://github.com/TIGRINIILEV69/password-generator/releases/latest/download/Vanguard-x86_64.flatpak"><strong>Linux Flatpak</strong></a> ·
  <a href="https://github.com/TIGRINIILEV69/password-generator/releases/latest">Release notes</a>
</p>

<p align="center">
  <img src="assets/screenshots/light.png" width="47%" alt="Vanguard on Wayland in light mode with all four character groups selected">
  <img src="assets/screenshots/dark.png" width="47%" alt="Vanguard on Wayland in dark mode showing strength, bits and combinations">
</p>

## Install or update

**Windows (x64)** — Run `Vanguard-Setup-x64.exe` on [Windows 10 version 1809 or later, or Windows 11](https://doc.qt.io/qt-6.10/windows.html). This unsigned installer includes Qt and adds Start menu and desktop shortcuts for your account.

**Linux (x86-64)** — Open the Flatpak in your software center or run this command in your downloads folder with [Flatpak](https://flatpak.org/setup/) installed.

```sh
flatpak install --user ./Vanguard-x86_64.flatpak
```

## Generate passwords

Choose 4–128 characters and up to 50 passwords. Each password includes every selected character group. The strength meter shows the bits of randomness and the number of possible passwords.

All controls fit at the [minimum window size](assets/screenshots/minimum.png). Make the window taller to [see more passwords](assets/screenshots/batch.png) without regenerating them.

**Ctrl+R** regenerates · **Ctrl+H** hides or reveals · **Ctrl+C** copies all

In **Settings**, choose Light, Dark or System and set the clipboard timeout. The default is 30 seconds. Clipboard managers may keep a copy.

## Build from source

- **Linux** — Install GNU Make, a C++17 compiler and Qt 6.6+ with qmake6, Quick Controls, Shapes, Widgets and SVG. Run `make run`, `make test` or `make install`.
- **Windows** — Install Qt 6.10.3 for MinGW x64, MinGW 13.1 and NSIS 3. With Qt and MinGW on PATH, run `.\packaging\windows.ps1` in PowerShell to build, test and package the installer in `dist`.

[MIT license](LICENSE) · [Windows dependencies](packaging/THIRD-PARTY.txt)
