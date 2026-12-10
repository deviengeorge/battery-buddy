<div align="center">

<img src="assets/preview-15.png" alt="battery-buddy low-battery popup: a hungry cartoon battery asking for the charger in Egyptian Arabic" width="100%">

# battery-buddy 🔋

**Your laptop battery begs you for the charger in funny Egyptian Arabic, and calls you by your name.**

A tiny Wayland popup for Hyprland, Sway, Niri and other wlroots compositors, built with [Quickshell](https://quickshell.outfoxxed.me).

</div>

## Install

```bash
BUDDY_NAME="Sara" bash <(curl -fsSL https://raw.githubusercontent.com/deviengeorge/battery-buddy/main/install.sh)
```

Then preview it without waiting for a low battery:

```bash
battery-buddy --test 10
```

## How it works

1. A user service checks the battery every 30 seconds.
2. While discharging, a popup shows once at **25, 20, 15, 10, 5 and 3%**.
3. Each level has its own mood, color and animation: tired, hungry, crying, panicking, saying goodbye.
4. The popup closes when you plug in the charger, click the button or press `Esc`.

## Settings

`~/.config/battery-buddy/config`:

```bash
NAME="Sara"     # what the battery calls you; empty = "صاحبي"
BATTERY=""      # e.g. BAT1; empty = first battery found
INTERVAL=30     # seconds between checks
```

Apply with `systemctl --user restart battery-buddy`.

## Needs

1. A Wayland compositor with layer-shell support (Hyprland, Sway, Niri, river…)
2. `quickshell`
3. The **Cairo** font, for the Arabic text

## Uninstall

```bash
systemctl --user disable --now battery-buddy
rm -rf ~/.local/share/battery-buddy ~/.local/bin/battery-buddy ~/.config/systemd/user/battery-buddy.service ~/.config/battery-buddy
```

## License

MIT
