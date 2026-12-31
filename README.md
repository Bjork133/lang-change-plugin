# Terminal layout for Serpantinum

Switches the keyboard layout to English every time a terminal window opens, so commands start typing in
the right layout. It replaces the usual `~/.zshrc` / `~/.bashrc` snippet (calling `hyprctl` on shell
start) with one plugin that works for every terminal, not just the shells that source that file.

## Requirements

- Serpantinum 2.8.1 or newer.
- The command of your compositor (one of them is enough):
  - `hyprctl` — Hyprland
  - `swaymsg` — Sway
  - `niri` — Niri
  - `mmsg` — MangoWC
  - `umbriel` — Umbriel

## Install

From the marketplace, or from the terminal:

```sh
serpantinum plugin install Bjork133/lang-change-plugin
```

For development, link the checkout instead:

```sh
serpantinum plugin link .
```

## Use

Open a terminal window: the layout switches to the English entry of `kb_layout` (position `0` by
default). Windows that are already open when the plugin loads or the shell starts do not trigger a
switch.

Settings live in **Settings → Plugins → Terminal layout**:

- **English layout index** — which layout position in `kb_layout` is English (default `0`, i.e. the
  first entry, `us` in `kb_layout = "us,ru"`). Used by Hyprland, Sway and Niri. MangoWC and Umbriel
  only have "next layout", so the plugin uses it there when the current layout is not US/EN.
- **Terminal window IDs** — comma-separated app IDs that count as a terminal. Matching is
  case-insensitive; a full reverse-DNS ID or its last part works (`org.wezfurlong.wezterm` matches
  `wezterm`). The default list covers kitty, Alacritty, foot, WezTerm, Ghostty, Konsole, GNOME
  Terminal, GNOME Console, xterm, urxvt/rxvt, st, Terminator, Tilix, Sakura, QTerminal, LXTerminal,
  Xfce Terminal, MATE Terminal, Termite, Hyper, Tabby, Tilda, Guake, Yakuake, Cosmic Term, Ptyxis,
  BlackBox, Warp, cool-retro-term, aterm and mlterm.

If the terminal you use is missing from the list, add its window app ID (see `hyprctl clients` class
or `swaymsg -t get_tree` app_id) to the setting.

If you had the old startup snippet in your shell config, remove it so the layout is not switched
twice:

```sh
if [[ "$(ps -o comm= -p $PPID 2>/dev/null)" == (kitty|alacritty|foot|wezterm|konsole|xterm) ]]; then
  hyprctl switchxkblayout all 0 >/dev/null 2>&1
fi
```

## Permissions

- **Windows and workspaces (`compositor`)** — watches the window list to notice a new terminal window.
  The plugin reads only window IDs and app IDs; it does not save or send them anywhere.
- **Run commands (`exec`)** — runs the compositor command that switches the layout:
  - Hyprland: `hyprctl switchxkblayout all <index>`
  - Sway: `swaymsg input type:keyboard xkb_switch_layout <index>`
  - Niri: `niri msg action switch-layout <index>`
  - MangoWC: `mmsg dispatch switch_keyboard_layout`
  - Umbriel: `umbriel msg keyboard-layout-next`

No internet access, no files written, no other programs. No state is kept besides the two plugin
settings.

## Remove

Turn the plugin off or run `serpantinum plugin remove bjork133.lang-change`. Nothing in your
compositor or shell config is changed by the plugin, so there is nothing to undo.

MIT license.
