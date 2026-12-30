<h1 align="center">Vanguard</h1>
<p align="center">Generate passwords offline on Linux. No account or password history.</p>
<p align="center">
  <a href="https://github.com/TIGRINIILEV69/password-generator/releases/latest/download/Vanguard-x86_64.flatpak"><strong>Download Flatpak</strong></a> ·
  <a href="https://github.com/TIGRINIILEV69/password-generator/releases/tag/v1.2.3">What's new in 1.2.3</a> ·
  <a href="assets/screenshots/batch.png">Expanded list</a>
</p>

<p align="center">
  <img src="assets/screenshots/light.png" width="47%" alt="Vanguard on Wayland in light mode with all four character groups selected">
  <img src="assets/screenshots/dark.png" width="47%" alt="Vanguard on Wayland in dark mode showing strength, bits and combinations">
</p>

## Install or update

On **Linux x86-64**, open the downloaded file in your software center or run this command in your downloads folder with [Flatpak](https://flatpak.org/setup/) installed.

```sh
flatpak install --user ./Vanguard-x86_64.flatpak
```

Open **Vanguard** from your app menu. Choose 4–128 characters and 1–50 passwords. Each password includes every selected character group.

## Using Vanguard

- All controls fit at the [minimum size of 414 × 601](assets/screenshots/minimum.png). Make the window taller to see more passwords without changing them.
- The meter shows one of ten strength levels, randomness in bits and the number of possible passwords.
- In **Settings**, choose Light, Dark or System and set the clipboard timeout. The default is 30 seconds. Clipboard managers may keep a copy.

**Ctrl+R** regenerates · **Ctrl+H** hides or reveals · **Ctrl+C** copies the batch

## Build from source

With GNU Make, a C++17 compiler and Qt 6.6+ (qmake6, Quick Controls, Shapes, Widgets and SVG), run `make run`. Use `make test` to check the app or `make install` to install it for your user.

[MIT license](LICENSE)
