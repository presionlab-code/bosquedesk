<p align="center"><img src="docs/icono.png" alt="A deer on a rock, mountains at sunset" width="150"></p>

<h1 align="center">Bosquedesk</h1>

<p align="center">by <b>PRESIONLAB</b><br>
The same forest from the moment you turn your computer on until you turn it off.<br>
For <a href="https://omarchy.org"><b>Omarchy</b></a> · <a href="README.md">Español</a></p>

<p align="center"><img src="docs/capturas/dia.webp" alt="The desktop by day" width="100%"></p>

## Why Omarchy

Omarchy is the operating system I use, and I like it a lot. It is Arch Linux with Hyprland already set up:
windows tile themselves, almost everything is done from the keyboard, and every part can be changed. Bosquedesk is
my way of having it: still the same Omarchy, with another landscape and windows that always tile.

It is a separate project, made for the love of it, with no official ties to Omarchy.

## What you get

- **Sunset by day, nightfall by night.** Follows the sun at your time zone's city, worked out offline.
- **Time, weather, calendar and world clock in one window**, behind a single bar button.
- **SUPER + Space opens just the search box.** Press the down arrow for the whole menu.
- **A lock screen** with the time behind the mountains, plus 36 original icons and orange folders.
- **Always tiling** (optional): no dock, no title bars, and clicking a workspace never changes its layout.
- **Boot and shutdown** (optional): a light walks along the mountains while your computer starts.

<p align="center">
  <img src="docs/capturas/hora.webp" alt="Time, weather, calendar and world clock" width="49%">
  <img src="docs/capturas/bloqueo.webp" alt="Lock screen" width="49%">
</p>

## Install

You need **Omarchy 4.6 or newer**.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/presionlab-code/bosquedesk/main/instalar.sh)
```

It asks what you want and saves your current setup first. The installer speaks English or Spanish, following your system.

**About the boot part:** it is off by default. It changes the Limine menu and rebuilds your boot image. It is made for Omarchy's
standard boot and has been tested on one computer, at 1920×1080. Back up what matters first. If something goes wrong, start from
**Snapshots** in the boot menu and remove it.

## Update and remove

Omarchy menu → **Appearance → Bosquedesk → Update** or **Remove**, or `bosquedesk update` / `bosquedesk remove`.
Removing brings back your theme, bar, dock and window layouts.

## Settings

- `bosquedesk when` shows when the background changes.
- `~/.config/bosquedesk.json` with `{"lat": 40.42, "lon": -3.70}` follows the sun somewhere else.
- **SUPER + T** floats a single window when you need it.

## License

Free software under the **GNU GPL version 3** ([LICENSE](LICENSE)). The PRESIONLAB name and logo are trademarks of PRESIONLAB and
must not be altered. Third-party parts are listed in [LICENCIAS.md](LICENCIAS.md).
