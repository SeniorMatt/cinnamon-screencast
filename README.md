# cinnamon-screencast

Screencast implementation for Linux Mint 27 Cinnamon on Wayland.

Screen sharing does not work in the Cinnamon Wayland session: OBS has no
"Screen Capture (PipeWire)" source, and browsers and chat apps cannot share a
screen or a window. This package adds the missing pieces:

- patched `muffin` and `cinnamon` that answer the `org.gnome.Mutter.ScreenCast`,
  `org.gnome.Mutter.RemoteDesktop` and `org.gnome.Shell.Introspect` interfaces
- `cinnamon-screencast-fix`, which sends the screen cast portal to
  `xdg-desktop-portal-gnome` and starts it the way Cinnamon needs

This is a temporary workaround until the fix is in Linux Mint itself.
The patched packages are stock Mint 27 (muffin 6.8.9, cinnamon 6.8.7) with
only the screencast patches added, versioned `+screencast1`.

## Install

```
wget -O /tmp/csr.deb https://seniormatt.github.io/cinnamon-screencast/cinnamon-screencast-repo.deb
sudo apt install /tmp/csr.deb && sudo apt update && sudo apt install cinnamon-screencast-fix
```

Then log out and back in (Cinnamon on Wayland).

When Mint publishes a newer muffin or cinnamon, `apt upgrade` replaces the
patched ones by itself. The plain .deb files are also on the
[releases page](https://github.com/SeniorMatt/cinnamon-screencast/releases).

## Check

```
./screencast-check.sh
```

It only reads things and prints a report: who owns the D-Bus names, which
portal backends are used, and whether screen sources are offered. Then try
OBS > Sources > Screen Capture (PipeWire), or share your screen in a browser.

## Remove

```
sudo apt purge cinnamon-screencast-fix cinnamon-screencast-repo
sudo apt update
sudo apt install --allow-downgrades muffin=6.8.9+mint27 libmuffin0=6.8.9+mint27 gir1.2-meta-muffin-0.0=6.8.9+mint27 muffin-common=6.8.9+mint27 cinnamon=6.8.7+mint27 cinnamon-common=6.8.7+mint27
sudo apt autoremove --purge
```

Or run `./remove.sh`, which does the same for every package it finds at a
`+screencast` version. Log out and back in afterwards.

## License

GPL-2.0-or-later, like muffin and cinnamon.
