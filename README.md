<h1 align="center">Vanguard</h1>
<p align="center">An offline password generator for Linux. No accounts or password history.</p>

<p align="center"><img src="assets/preview.png" width="496" alt="Vanguard in light mode with a light password panel, blue numbers and orange symbols"></p>

## Install on Linux

Download [Vanguard for x86-64](https://github.com/TIGRINIILEV69/password-generator/releases/latest/download/Vanguard-x86_64.flatpak) and open it in your software center. With [Flatpak](https://flatpak.org/setup/) installed, you can also run this from your downloads folder.

```sh
flatpak install --user ./Vanguard-x86_64.flatpak
```

Open **Vanguard** from your app menu. Choose a length (4–128), character groups and quantity (1–50). Every password includes each selected group. Make the window taller to [see more passwords at once](https://github.com/TIGRINIILEV69/password-generator/blob/main/assets/batch.png).

In **Settings**, choose Light, Dark or System. The password panel follows your theme. In light mode, numbers are blue and symbols are orange.

**Ctrl+R** regenerates · **Ctrl+H** hides or reveals · **Ctrl+C** copies the batch

The meter rates your settings from **Extremely Weak** to **Maximum Strength**. The count shows how many passwords fit those settings. Vanguard clears its clipboard entry after 30 seconds by default. Clipboard managers may keep a copy.

## Build from source

With GNU Make, a C++17 compiler and Qt 6.6+ (qmake6, Quick Controls, Shapes, Widgets and SVG), run `make run`. Use `make test` to check the app or `make install` to install it for your user.

[MIT license](LICENSE)
