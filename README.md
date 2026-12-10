# Modern Switcher

A radial (wheel-shaped) Alt+Tab window switcher for **KDE Plasma 6**.
QML only: no C++, no KWin patching.

<!-- Add screenshots here: ![Modern Switcher](screenshots/wheel.png) -->

## Features

- One slice per open window, always filling the full circle (icons shrink when there are many windows)
- Real app icons from your icon theme
- Live window preview in the center (app name, thumbnail, window title)
- Selected slice: wedge, bright arc and soft glow that rotate by the shortest path
- Accent color: one fixed color (default), per-app colors, or your Plasma accent color
- Window-count badge when an app has several windows
- Transparent (adjustable opacity) or solid background
- Mouse: click a slice to activate it. Hover and scroll selection are available as options
- Keys: arrows, 1-8, PageUp/PageDown (jump by 8), if your session delivers them to the switcher
- Follows Plasma's animation settings

> Inspired by the radial layout idea of Roundel (Windows). This is an independent implementation.
> A similar idea also exists as "Pie tab switcher" on the KDE Store; Modern Switcher differs by its live center preview, accent colors and adjustable background.

## Install

From the KDE Store: **System Settings > Window Management > Task Switcher > Get New Task Switcher**, then select **Modern Switcher**.

Manually:

```bash
unzip modern-switcher.zip
kpackagetool6 --type KWin/WindowSwitcher --install modern-switcher
```

Then open **System Settings > Window Management > Task Switcher**, pick **Modern Switcher** and press Apply.

Upgrade: `kpackagetool6 --type KWin/WindowSwitcher --upgrade modern-switcher`
Remove: `kpackagetool6 --type KWin/WindowSwitcher --remove org.anugrahndy.modernswitcher`

If a new version does not show up, log out and back in.

## Settings

There is no settings page yet. Edit the options at the top of `contents/ui/Theme.qml`
(for example `transparentMode`, `bgOpacity`, `accentMode`, `fixedAccent`, `mouseHover`), then upgrade the package.
The installed copy lives in `~/.local/share/kwin/tabbox/org.anugrahndy.modernswitcher/`.

Note: QML cannot blur the desktop behind a round window, so the "blur" option is a soft frosted highlight, not a real blur.

## Troubleshooting

```bash
journalctl -b | grep kwin_tabbox
```

Set `debug` to `true` in `Theme.qml` for extra log lines.

## Compatibility

Developed and tested on Plasma 6.7 (Wayland). X11, multi-monitor and other Plasma versions are untested: reports are welcome.

## License

GPL-3.0-or-later. See `LICENSE`.
Author: anugrahndy. Donations: https://saweria.co/anugrahndy
