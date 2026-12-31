import QtQuick
import qs.sdk

PluginMain {
    id: root

    property var comp: plugin.compositor
    property var known: ({})
    property bool ready: false
    property var warned: ({})

    onCompChanged: {
        armTimer.stop();
        root.known = ({});
        root.ready = false;
        if (root.comp) {
            root.sync();
            armTimer.restart();
        }
    }

    Component.onCompleted: root.sync()

    Timer {
        id: armTimer
        interval: 800
        repeat: false
        onTriggered: {
            root.sync();
            root.ready = true;
        }
    }

    Connections {
        target: root.comp
        function onWindowsChanged() { root.sync(); }
    }

    function termList() {
        return String(plugin.setting("terminals", ""))
            .toLowerCase().split(",")
            .map(s => s.trim()).filter(s => s !== "");
    }

    function isTerminal(appId, list) {
        let id = String(appId || "").toLowerCase().replace(/\.desktop$/, "");
        if (id === "") return false;
        let tail = id.split(".").pop();
        for (let i = 0; i < list.length; i++) {
            if (list[i] === id || list[i] === tail) return true;
        }
        return false;
    }

    function sync() {
        let c = root.comp;
        if (!c) {
            root.ready = false;
            return;
        }
        let wins = c.windows || [];
        let next = ({});
        let list = root.ready ? root.termList() : [];
        let opened = false;
        for (let i = 0; i < wins.length; i++) {
            let w = wins[i];
            if (!w || w.id === undefined) continue;
            let key = String(w.id);
            next[key] = true;
            if (root.ready && !root.known[key] && root.isTerminal(w.appId, list)) opened = true;
        }
        root.known = next;
        if (!root.ready) {
            root.ready = true;
            return;
        }
        if (opened) root.switchLayout(c);
    }

    function switchLayout(c) {
        if (!plugin.permissions.has("exec")) {
            plugin.log.warn("exec permission is off");
            return;
        }
        let idx = Number(plugin.setting("layoutIndex", 0));
        if (!isFinite(idx) || idx < 0) idx = 0;
        idx = Math.floor(idx);
        let name = String(c.name || "").toLowerCase();
        let cmd = [];
        if (name === "hyprland") {
            cmd = ["hyprctl", "switchxkblayout", "all", String(idx)];
        } else if (name === "sway") {
            cmd = ["swaymsg", "input", "type:keyboard", "xkb_switch_layout", String(idx)];
        } else if (name === "niri") {
            cmd = ["niri", "msg", "action", "switch-layout", String(idx)];
        } else if (name === "mango" || name === "umbriel") {
            // These compositors can only cycle to the next layout.
            let cur = String(c.keyboardLayout || "").toUpperCase();
            if (cur === "US" || cur === "EN") return;
            cmd = name === "mango"
                ? ["mmsg", "dispatch", "switch_keyboard_layout"]
                : ["umbriel", "msg", "keyboard-layout-next"];
        } else {
            return;
        }
        let started = plugin.exec(cmd, function(code, out, err) {
            if (code === 0) return;
            let program = cmd[0];
            if (code === -1) {
                plugin.log.warn(program + " is not installed");
                if (!root.warned[program]) {
                    root.warned[program] = true;
                    plugin.notify(
                        plugin.t("missing_title", "Terminal layout: program missing"),
                        plugin.t("missing_body", "{program} is not installed; the keyboard layout cannot be switched.")
                            .replace("{program}", program));
                }
            } else {
                plugin.log.warn(program + " exited with code " + code + ": " + String(err || "").trim());
            }
        });
        if (!started) plugin.log.warn("could not run " + cmd[0]);
    }
}
