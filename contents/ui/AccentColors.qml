// SPDX-FileCopyrightText: 2026 anugrahndy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

// App -> accent color + display name map.
// Matching uses the icon name (when readable) AND the last segment of the window title
// (e.g. "Title - Mozilla Firefox" -> "Mozilla Firefox"). Unknown apps get a stable generated color.
QtObject {
    id: root

    readonly property color fallbackColor: Kirigami.Theme.highlightColor

    // exact = must match exactly; has = may contain (lowercase)
    readonly property var rules: [
        { n: "VS Code", c: "#2b9af3", exact: ["code", "code-oss"], has: ["visual-studio-code", "visual studio code", "vscode", "vscodium"] },
        { n: "Brave", c: "#fb542b", exact: [], has: ["brave"] },
        { n: "Edge", c: "#2bb4d6", exact: ["microsoft-edge-stable", "msedge"], has: ["microsoft-edge", "microsoft edge"] },
        { n: "Firefox", c: "#ff7139", exact: [], has: ["firefox"] },
        { n: "Chrome", c: "#4285f4", exact: [], has: ["google-chrome", "google chrome"] },
        { n: "Chromium", c: "#4a90d9", exact: [], has: ["chromium"] },
        { n: "Dolphin", c: "#f5b83d", exact: ["system-file-manager", "org.kde.dolphin"], has: ["dolphin"] },
        { n: "Konsole", c: "#34c27a", exact: ["utilities-terminal", "org.kde.konsole"], has: ["konsole"] },
        { n: "Kate", c: "#1d99f3", exact: ["kate", "org.kde.kate"], has: [] },
        { n: "Settings", c: "#8d95a3", exact: ["preferences-system", "systemsettings", "org.kde.systemsettings"], has: ["system settings"] },
        { n: "Discord", c: "#5865f2", exact: [], has: ["discord"] },
        { n: "Ollama", c: "#cfcfcf", exact: [], has: ["ollama"] },
        { n: "Calc", c: "#1fa65a", exact: ["calc"], has: ["libreoffice-calc", "libreoffice calc"] },
        { n: "Writer", c: "#2a6ebb", exact: ["writer"], has: ["libreoffice-writer", "libreoffice writer"] },
        { n: "Impress", c: "#d9531e", exact: ["impress"], has: ["libreoffice-impress", "libreoffice impress"] },
        { n: "Spotify", c: "#1db954", exact: [], has: ["spotify"] },
        { n: "Telegram", c: "#2aabee", exact: [], has: ["telegram"] },
        { n: "VLC", c: "#ff8800", exact: ["vlc"], has: ["vlc media player"] },
        { n: "Steam", c: "#1b88c8", exact: ["steam"], has: [] },
        { n: "Slack", c: "#e01e5a", exact: [], has: ["slack"] },
        { n: "Zoom", c: "#2d8cff", exact: [], has: ["zoom"] },
        { n: "Obsidian", c: "#7c3aed", exact: [], has: ["obsidian"] },
        { n: "Thunderbird", c: "#0a84ff", exact: [], has: ["thunderbird"] },
        { n: "Okular", c: "#3a7bd5", exact: [], has: ["okular"] },
        { n: "Gwenview", c: "#2f9fd8", exact: [], has: ["gwenview"] }
    ]

    // Last segment of the title: "a - b - App Name" -> "App Name"
    function lastSegment(title) {
        var parts = String(title || "").split(/\s[\u2014\u2013\-|]\s/);
        return String(parts[parts.length - 1] || "").trim();
    }

    // "org.kde.kate" -> "Kate", "firefox-esr" -> "Firefox esr"
    function pretty(name) {
        var s = String(name || "");
        var dot = s.lastIndexOf(".");
        if (dot >= 0 && dot < s.length - 1)
            s = s.substring(dot + 1);
        s = s.replace(/[-_]+/g, " ").trim();
        return s.length > 0 ? s.charAt(0).toUpperCase() + s.substring(1) : "";
    }

    // Stable fallback color per app: the same app always gets the same color, different apps differ.
    // Set to false to use the Plasma highlight color as the fallback instead.
    readonly property bool hashFallback: true

    function hashColor(key) {
        var h = 7;
        var s = String(key || "window");
        for (var i = 0; i < s.length; ++i)
            h = (h * 31 + s.charCodeAt(i)) % 360;
        return Qt.hsla(h / 360, 0.62, 0.58, 1);
    }

    function matches(r, ic, sl) {
        for (var e = 0; e < r.exact.length; ++e) {
            if (ic === r.exact[e] || sl === r.exact[e])
                return true;
        }
        for (var h = 0; h < r.has.length; ++h) {
            if ((ic !== "" && ic.indexOf(r.has[h]) >= 0) || (sl !== "" && sl.indexOf(r.has[h]) >= 0))
                return true;
        }
        return false;
    }

    // Returns { key, name, color }. key is used to count windows per app.
    function resolve(iconName, title) {
        var ic = String(iconName || "").toLowerCase();
        var seg = lastSegment(title);
        var sl = seg.toLowerCase();
        var full = String(title || "").toLowerCase();
        // Pass 1: icon name + last title segment
        for (var i = 0; i < rules.length; ++i) {
            if (matches(rules[i], ic, sl))
                return { key: rules[i].n.toLowerCase(), name: rules[i].n, color: rules[i].c };
        }
        // Pass 2: app name anywhere in the title (long, distinctive names only)
        for (var j = 0; j < rules.length; ++j) {
            for (var h = 0; h < rules[j].has.length; ++h) {
                if (rules[j].has[h].length >= 5 && full.indexOf(rules[j].has[h]) >= 0)
                    return { key: rules[j].n.toLowerCase(), name: rules[j].n, color: rules[j].c };
            }
        }
        var nm = ic !== "" ? pretty(ic) : seg;
        if (nm === "")
            nm = "Window";
        var key = ic !== "" ? ic : (sl !== "" ? sl : "window");
        return { key: key, name: nm, color: hashFallback ? hashColor(key) : fallbackColor };
    }
}
