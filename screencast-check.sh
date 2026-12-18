#!/bin/bash
# Read-only check for screen recording / sharing in the Cinnamon Wayland session.
# Run it inside the session (a terminal in Cinnamon) and send the output.
h() { printf '\n== %s\n' "$1"; }
pid_of() { gdbus call --session -d org.freedesktop.DBus -o /org/freedesktop/DBus -m org.freedesktop.DBus.GetConnectionUnixProcessID "$1" 2>/dev/null | tr -dc 0-9; }
who_owns() {
    o=$(gdbus call --session -d org.freedesktop.DBus -o /org/freedesktop/DBus -m org.freedesktop.DBus.GetNameOwner "$1" 2>/dev/null | tr -d "(),'")
    if [ -z "$o" ]; then echo "$1: NO OWNER"; return; fi
    p=$(pid_of "$o"); echo "$1: $o pid=$p $(cat /proc/$p/cmdline 2>/dev/null | tr '\0' ' ' | cut -c1-80)"
}
prop() { gdbus call --session -d "$1" -o "$2" -m org.freedesktop.DBus.Properties.Get "$3" AvailableSourceTypes 2>&1 | head -1 | cut -c1-120; }

h "session"
echo "XDG_SESSION_TYPE=$XDG_SESSION_TYPE WAYLAND_DISPLAY=$WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=$XDG_CURRENT_DESKTOP"
echo "systemd user env:"; systemctl --user show-environment 2>&1 | grep -E '^(XDG_SESSION_TYPE|WAYLAND_DISPLAY|XDG_CURRENT_DESKTOP)=' || echo "  (none of them set)"
echo "graphical-session.target: $(systemctl --user is-active graphical-session.target 2>&1)"

h "who owns the D-Bus names"
who_owns org.gnome.Mutter.ScreenCast 2>/dev/null
who_owns org.gnome.Mutter.RemoteDesktop
who_owns org.gnome.Shell.Introspect
who_owns org.freedesktop.portal.Desktop
who_owns org.freedesktop.impl.portal.desktop.gnome

h "portal backends"
for f in /etc/xdg/xdg-desktop-portal/x-cinnamon-portals.conf /usr/share/xdg-desktop-portal/portals.conf; do
    [ -e "$f" ] && { echo "-- $f"; cat "$f"; }
done
ls /usr/share/xdg-desktop-portal/portals 2>/dev/null | tr '\n' ' '; echo
for u in xdg-desktop-portal xdg-desktop-portal-gnome; do
    printf '%s: %s' "$u" "$(systemctl --user is-active $u 2>&1)"
    [ -e /etc/systemd/user/$u.service.d/x-cinnamon.conf ] && printf ' (start-order fix installed)'
    echo
done
echo "screencast backend runs with: $(for p in $(pgrep -f '^/usr/libexec/.*xdg-desktop-portal-gnome|x-cinnamon-xdpg'); do cat /proc/$p/environ 2>/dev/null | tr '\0' '\n' | grep -E '^XDG_SESSION_TYPE=' ; done | sort -u | tr '\n' ' ')"

h "screen sources offered (0 means OBS hides Screen Capture)"
echo "portal : $(prop org.freedesktop.portal.Desktop /org/freedesktop/portal/desktop org.freedesktop.portal.ScreenCast)"
echo "backend: $(prop org.freedesktop.impl.portal.desktop.gnome /org/freedesktop/portal/desktop org.freedesktop.impl.portal.ScreenCast)"

h "versions"
dpkg-query -W -f='${Package} ${Version}\n' xdg-desktop-portal xdg-desktop-portal-gnome xdg-desktop-portal-xapp xdg-desktop-portal-gtk muffin cinnamon libmuffin0 pipewire wireplumber obs-studio 2>/dev/null
flatpak list 2>/dev/null | grep -i -E 'obsproject|org.freedesktop.Platform\s' | head -3

h "last 40 relevant journal lines"
journalctl --user -b --no-pager 2>/dev/null | grep -i -E 'portal|screencast|mutter|xdpg|obs|pipewire' | tail -n 40 | cut -c1-220 | grep . || echo '(no journal lines)'
