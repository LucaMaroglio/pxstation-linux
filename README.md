<p align="center">
    <img src="docs/PxStationLogo.png#gh-light-mode-only" height="200" width="200" alt="PxStation"/>
    <img src="docs/PxStationLogo-Dark.png#gh-dark-mode-only" height="200" width="200" alt="PxStation"/>
</p>

# PxStation Linux

**English** | [Italiano](README.it.md)

> **PxStation Linux is a fork of the Linux port of
> [macos-spice-client](https://github.com/pawelwiecaszek/macos-spice-client)** by Paweł Więcaszek
> (MIT licence), renamed and maintained by Luca Maroglio. It belongs to the PxStation family together with
> [PxStation Mac](https://github.com/LucaMaroglio/pxstation-mac) and
> [PxStation Windows](https://github.com/LucaMaroglio/pxstation-win).

**Proxmox VE** virtual machines on the Linux desktop: VM list, power on and power off,
one-click connection and **automatic reconnection with a fresh ticket**. The VM screen is
displayed by `remote-viewer` (virt-viewer).

A single program with **two interfaces**: **GTK** for **Cinnamon** (Linux Mint) and **Qt** for
**KDE Plasma**. On first launch it picks the right one for the desktop by itself.

It is the Linux version of [macos-spice-client](https://github.com/pawelwiecaszek/macos-spice-client),
from which it takes the interface and the Proxmox logic. The SPICE protocol, instead of being
rewritten, is delegated to `remote-viewer`.

## Features

**Virtual machines** (main window)
- The VMs of all configured Proxmox servers, with their status (running, paused, stopped)
  refreshed every 10 seconds (Ctrl+R to refresh immediately).
- **Connect**, **Resume & Connect** or **Start & Connect**: the program starts the VM if needed,
  asks Proxmox for a fresh SPICE ticket and opens remote-viewer.
- **Power** menu (⏻ button or right click): Shut Down, Reboot, Pause, Resume,
  Reset… and Force Power Off… The last two ask for confirmation.

**Sessions**
- **Automatic reconnection** when the connection drops: each attempt uses a fresh ticket
  obtained from the API. There are 8 attempts, with increasing delays (1 → 30 s), and reconnection
  waits for the network to come back.
- There is no reconnection if you close the window yourself, nor when you shut down the VM from the program.
- If the VM turns out to be stopped, the notification and the menu offer **Start & Reconnect**.
- **Notification area icon** with the open sessions. Each one has the power menu,
  Try Now, Cancel Reconnection and Disconnect.

**`.vv` files**: you can also open the ones downloaded with the SPICE button in Proxmox. In
Preferences › General you can make the program the default application for `.vv` files.

**Security**
- Certificate verified by the system or by the cluster CA, or trusted after comparing its
  SHA-256 fingerprint. Verification cannot be disabled.
- API token secrets are stored in the keyring: GNOME Keyring on Cinnamon, KWallet on KDE.
- Temporary connection files are private and are deleted immediately.

## The two interfaces

| | Cinnamon | KDE Plasma 5 (X11) | KDE Plasma 6 (Wayland or X11) |
|---|---|---|---|
| Interface | GTK 3 | Qt 5 (PyQt5) | Qt 6 (PyQt6) |
| Notification area icon | XApp (Cinnamon applet) | StatusNotifierItem | StatusNotifierItem |
| Keyring | GNOME Keyring | KWallet or GNOME Keyring (Secret Service) | KWallet, or GNOME Keyring if installed (Secret Service) |
| Windows | Integrated title bar, switches | Toolbar, tabs, check boxes | same as Plasma 5 |

The choice is automatic: `XDG_CURRENT_DESKTOP` contains `KDE` → Qt, otherwise GTK. To force
one of the two: `LSC_UI=gtk` or `LSC_UI=qt`.

**Qt 5 or Qt 6.** Plasma integrates only the Qt version of its own session: Qt 5 on Plasma 5,
Qt 6 on Plasma 6. Only with that version does the program get the Breeze style, the selected icon theme and the
KDE dialogs. The program picks it from `KDE_SESSION_VERSION`; to force it:
`LSC_QT=5` or `LSC_QT=6`. If it is missing, the program uses the other version and reports it. In that case it still
reads the Plasma icon theme and opens files with the KDE dialog through the portal
(xdg-desktop-portal-kde), but the style remains the generic Qt one.

A version counts as available only if the package really contains `QtCore`, `QtGui` and
`QtWidgets` and these load. A package that is installed but broken is treated as missing,
with a warning that tells the two cases apart. For example, KDE neon shipped `python3-pyqt6` for Python 3.12
with `*.cpython-312-abi3-*.so` modules, which Python does not load. Both the program and `install.sh`
then fall back to the other version, if present. If neither loads, the program uses
the GTK interface.

**Integration with Plasma 6 on Wayland**
- Windows carry the id of the `.desktop` file (app_id): correct icon and task manager entry.
- When a `.vv` arrives from the browser, or the program is restarted or a quick action is used,
  the request is passed to the already running instance together with its activation token (xdg-activation).
  This way KWin really brings the right window to the front (the program window or, for
  a `.vv`, the remote-viewer one) instead of just making it flash.
- The quick actions of the `.desktop` file (Virtual Machines, Open Connection File…, Preferences)
  appear in the application menu and in the task manager.
- Notifications are associated with the program (`desktop-entry`). Those with a button (for example
  “Start & Reconnect”) stay until you use them or until the session changes state; before, instead,
  Plasma closed them after a few seconds and the button stopped working.

## Requirements

Everything is in the repositories of Linux Mint 22, Ubuntu 24.04, Kubuntu and KDE neon:

```bash
# common
sudo apt install virt-viewer python3-gi gir1.2-secret-1 gir1.2-notify-0.7
# Cinnamon
sudo apt install gir1.2-gtk-3.0 gir1.2-xapp-1.0
# KDE Plasma 6
sudo apt install python3-pyqt6
# KDE Plasma 5
sudo apt install python3-pyqt5
```

`install.sh` checks the ones required for the current desktop and reports what is missing. On KDE
one of the two PyQt versions is enough: if the session's version is missing, or does not load, the installation
continues with the other one and reports it.

## Installation

Without administrator privileges, for your user only:

```bash
./install.sh
```

Both interfaces are always installed; the one used depends on the desktop
at startup. To uninstall: `./uninstall.sh` (with `--purge` you also delete settings and
tokens).

### .deb package

To install the program for all users of the system (Linux Mint, Ubuntu, Kubuntu,
KDE neon) there is a Debian package. To build it, without administrator privileges:

```bash
packaging/deb/build-deb.sh --lint      # builds dist/pxstation-linux_<version>_all.deb and checks it
```

To install it, with its dependencies:

```bash
sudo apt install ./dist/pxstation-linux_0.3.2_all.deb
```

The ready-made package can also be downloaded from the
[Releases](https://github.com/LucaMaroglio/pxstation-linux/releases) page on GitHub.

To remove it: `sudo apt remove pxstation-linux`. Settings and tokens in the
keyring are kept.

The package is `Architecture: all`: it contains only Python and uses the libraries of the
distribution. This way the Qt interface uses the same Qt version as the Plasma session.

| Field | Packages |
|---|---|
| Depends | `virt-viewer`, `python3-gi`, `gir1.2-secret-1`, `gir1.2-notify-0.7`, `gir1.2-gtk-3.0` |
| Recommends | `python3-pyqt6` or `python3-pyqt5`, the Qt SVG engine, `xdg-desktop-portal` |
| Suggests | `gir1.2-xapp-1.0` (Cinnamon notification area icon, already present on Mint) |

On Plasma 5 also install `python3-pyqt5`. Otherwise apt chooses PyQt6 and the program
works, but without the Plasma style.

The package installs its files in `/usr/share/pxstation-linux` and the command
`/usr/bin/pxstation-linux`. It also adds the menu entry, the icons, the AppStream metadata and the
`man pxstation-linux` page. Do not use `install.sh` and the package together: the menu entry
created by `install.sh` in `~/.local` takes precedence over the package one. Before
installing the .deb, run `./uninstall.sh`.

## Configuring Proxmox

1. In Proxmox, create an API token: **Datacenter › Permissions › API Tokens**. The token must have
   **VM.Audit**, **VM.PowerMgmt** and **VM.Console**, for example the *PVEVMUser* role on `/vms`.
2. In the program, open **Preferences › Proxmox › Add** and enter host, port (8006), token
   ID (`user@pve!name`) and secret.
3. If the certificate is self-signed, compare its SHA-256 fingerprint with the one in
   **Proxmox › node › System › Certificates** before accepting it.

In the VMs: **SPICE** display and **spice-vdagent** (Linux) or **SPICE guest tools** (Windows).

## Code structure

```
pxstation/
  main.py      picks the interface for the desktop
  core/        everything that is shared, with no graphical code:
               Proxmox API and TLS, remote-viewer sessions and reconnection, settings,
               keyring, notifications, menu contents, texts
               (controller.py is the meeting point with the interfaces)
  gtk/         GTK 3 interface (Cinnamon)
  qt/          Qt interface (KDE Plasma): binding.py picks PyQt5 or PyQt6
data/          .desktop file, AppStream metainfo, icons, translations
packaging/deb/ Debian package scripts and files (build-deb.sh)
```

The interfaces only draw. Actions, texts and menu entries come from `core`, so
the two versions behave the same way and a fix applies to both. A test
checks that `core` imports neither GTK nor Qt.

Qt on Linux uses the GLib event loop, so the core (timers, processes, D-Bus via
Gio) works the same under both interfaces. The single instance and the hand-off of
`.vv` files also use the same D-Bus name.

## How it detects dropped connections

remote-viewer is started with `G_MESSAGES_DEBUG=virt-viewer` and its output goes to a
private file. The order of the messages tells apart:

- **server-side drop**: `main channel: closed` arrives before the channels are torn down;
- **closed by you**: remote-viewer tears down the channels first (`zap main channel`);
- **connection error** or authentication error, before the session opens.

The logic has been verified with remote-viewer 11.0.

## Development

```bash
python3 -m unittest discover -s tests -t . -v                     # tests
python3 tests/fake_proxmox.py --port 18006                       # fake Proxmox
LSC_UI=qt LSC_QT=5 LSC_DEBUG=1 XDG_CONFIG_HOME=/tmp/lsc ./bin/pxstation-linux
```

Note: the program is single-instance (D-Bus name `org.linuxspiceclient.LinuxSpiceClient`).
If the installed copy is running, a development copy started in the same session
passes its requests to it instead of starting. Before testing, close the installed copy.

If the notification area icon is enabled, closing the window does not quit the program, which
stays in the notification area. To exit use **Quit** (icon menu or Ctrl+Q). From a terminal
Ctrl+C is enough: SIGINT, SIGTERM and SIGHUP close the program like **Quit** with “Leave Open”,
so the remote-viewer windows stay open.

`tests/fake_proxmox.py` simulates the API (token `test@pve!spice`, secret
`11111111-2222-3333-4444-555555555555`) with real QEMU VMs exposing SPICE. With
`GET /test/drop/<vmid>` it simulates a dropped connection.

To test on KDE follow [docs/VERIFICA-KDE.md](docs/VERIFICA-KDE.md).

## Interface language

The interface is in **English** and **Italian** (same rules as PxStation Mac). In
**Preferences › General › Language** you choose the language or “System default”: in that case
the first supported language among `LANGUAGE`, `LC_ALL`, `LC_MESSAGES` and `LANG` applies, and if none is
supported English is used. The change takes effect the next time the program starts.

The texts in the code are in English and go through `_()` (`pxstation/core/i18n.py`); the
translations are in `data/locale/<language>.json`. To add a language, a new file
with the same keys as `it.json` is enough: it shows up in the preferences by itself. `tests/test_i18n.py` checks
that the Italian catalogue contains all the texts.

## What's new in PxStation Linux 0.3.2

- **.deb package** for Linux Mint, Ubuntu, Kubuntu and KDE neon (`packaging/deb/build-deb.sh`),
  with menu entry, icons, AppStream metadata and `man` page.
- **PyQt5 or PyQt6 only if it really works**: a PyQt package that is installed but broken (for example
  KDE neon's PyQt6 for Python 3.12) no longer blocks startup. The program and `install.sh`
  fall back to the other Qt version, or to GTK, and report it.
- **Ctrl+C, SIGTERM and SIGHUP close the program** like **Quit**, leaving the remote-viewer
  windows open. Before, when started from a terminal, the program did not stop.
- The Python package is now called `pxstation` (previously `linux_spice_client`). Settings,
  tokens and D-Bus identifiers do not change.
- Tests: the tests with Italian texts no longer depend on the execution order.

## What's new in PxStation Linux 0.3.1

- New name (PxStation Linux), icon and logo; About box with name, version and “2026 - Luca Maroglio”.
- Interface in English and Italian with language selection in the preferences.
- The settings of the previous version (`~/.config/linux-spice-client`) are copied on first
  launch; the tokens stay in the keyring. The old installation (`~/.local/share/linux-spice-client`)
  must be removed with the `uninstall.sh` of the previous version.

## Licence

MIT. Interface, Proxmox logic and original icon derive from macos-spice-client © Paweł Więcaszek
(MIT): see `NOTICE`. PxStation Linux changes © 2026 Luca Maroglio.
