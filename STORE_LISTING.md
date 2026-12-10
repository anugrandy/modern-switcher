# KDE Store listing

**Title:** Modern Switcher
**Category:** KWin Switching Layouts
**Short description:** A radial wheel Alt+Tab window switcher for KDE Plasma 6.
**Tags:** alt-tab, radial, circular, wheel, plasma-6
**License:** GPL-3.0-or-later (GPLv3)
**Source:** https://github.com/anugrandy/modern-switcher
**Version:** 0.1.0

**Description:**
Replace the list with a wheel. Modern Switcher shows your open windows as slices around a circle, with real app icons, a live preview in the center, and a glowing accent that follows your selection. Choose a transparent background (adjustable) or a solid one. The wheel grows with your windows: 2 windows give two big slices, 20 windows give twenty small ones. Works with the normal Alt+Tab shortcuts, keyboard keys and mouse click.

**Install:** System Settings > Window Management > Task Switcher > Get New Task Switcher, then select Modern Switcher.

**Settings:** Edit the options at the top of contents/ui/Theme.qml (accent color, opacity, mouse options), then upgrade the package.

**Notes:**
- QML cannot blur the desktop behind a round window, so the blur option is a soft frosted highlight.
- Tested on Plasma 6.7 (Wayland). X11 and multi-monitor are untested.
- Similar to "Pie tab switcher" in spirit; Modern Switcher adds a live center preview, accent colors and an adjustable background.

**Credits:** Created by anugrahndy. Donations welcome: https://saweria.co/anugrahndy
