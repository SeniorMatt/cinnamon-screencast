# cinnamon-screencast

Screencast implementation for Linux Mint 27 Cinnamon on Wayland.

Screen sharing does not work in the Cinnamon Wayland session: OBS has no
"Screen Capture (PipeWire)" source, and browsers and chat apps cannot share a
screen or a window. This package adds the missing pieces:

- patched `muffin` and `cinnamon` that answer the `org.gnome.Mutter.ScreenCast`,
  `org.gnome.Mutter.RemoteDesktop` and `org.gnome.Shell.Introspect` interfaces
- `cinnamon-screencast-fix`, which sends the screen cast portal to
  `xdg-desktop-portal-gnome` and starts it the way Cinnamon needs

![OBS recording the screen with Screen Capture (PipeWire)](screenshots/obs.png)

![The Share Screen dialog](screenshots/share-dialog.png)

This is a temporary workaround until the fix is in Linux Mint itself.
The patched packages are stock Mint 27 (muffin 6.8.9, cinnamon 6.8.7) with
only the screencast patches added, versioned `+screencastN`. The patches are in
[patches](patches), the stock source packages are on the releases page.

## Install

```
wget -O /tmp/csr.deb https://seniormatt.github.io/cinnamon-screencast/cinnamon-screencast-repo.deb
sudo apt install /tmp/csr.deb && sudo apt update && sudo apt install --no-install-recommends cinnamon-screencast-fix
```

Then log out and back in (Cinnamon on Wayland).

When Mint publishes a newer muffin or cinnamon, `apt upgrade` replaces the
patched ones by itself. The plain .deb files are also on the
[releases page](https://github.com/SeniorMatt/cinnamon-screencast/releases).

## Compatibility: force MemFd for screen sharing

With a Muffin build including this patch, DMA-BUF and MemFd are both
available by default. If an app opens a stream but sends black video or
never produces an encoded frame, try
setting `MUFFIN_SCREEN_CAST_FORCE_MEMFD=1` in the Cinnamon session's
environment (for example in `/etc/environment` on Mint with LightDM), then
log out and back in. Set it before Cinnamon starts, not just in the meeting
app. Remove the setting and log in again to restore normal negotiation.

This only affects screen-capture streams; desktop rendering and hardware
video decoding are unchanged. MemFd may incur more CPU or memory traffic.

## Check

```
wget -qO- https://raw.githubusercontent.com/SeniorMatt/cinnamon-screencast/main/screencast-check.sh | bash
```

It only reads things and prints a report: who owns the D-Bus names, which
portal backends are used, and whether screen sources are offered. Then try
OBS > Sources > Screen Capture (PipeWire), or share your screen in a browser.

## Remove

```
wget -qO- https://raw.githubusercontent.com/SeniorMatt/cinnamon-screencast/main/remove.sh | sh
```

It removes the fix and the repository, puts the stock Mint muffin and
cinnamon back, and drops the portal packages that came in with it
(`xdg-desktop-portal-gnome` and what it pulled in), unless you installed
them yourself. Log out and back in afterwards.

By hand:

```
sudo apt purge cinnamon-screencast-fix cinnamon-screencast-repo xdg-desktop-portal-gnome
sudo apt update
sudo apt install --allow-downgrades muffin=6.8.9+mint27 muffin-common=6.8.9+mint27 libmuffin0=6.8.9+mint27 gir1.2-meta-muffin-0.0=6.8.9+mint27 cinnamon=6.8.7+mint27 cinnamon-common=6.8.7+mint27
sudo apt autoremove --purge
```

## License

GPL-2.0-or-later, like muffin and cinnamon.
