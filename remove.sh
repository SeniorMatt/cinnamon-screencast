#!/bin/sh
# Takes the screen sharing workaround out and puts the stock Mint packages back.
set -e
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"

# The portal backend came in as a dependency; if you did not install it yourself it goes too.
extra=
apt-mark showauto | grep -qx xdg-desktop-portal-gnome && extra=xdg-desktop-portal-gnome
apt-get purge -y cinnamon-screencast-fix cinnamon-screencast-repo $extra
apt-get update

# Every package still at one of our versions goes back to the newest other version.
args=
for pkg in $(dpkg-query -W -f='${Package} ${Version}\n' | awk '/\+screencast/ {print $1}'); do
    stock=$(apt-cache madison "$pkg" | awk -F'|' '{gsub(/ /,"",$2); print $2}' | grep -v screencast | head -n 1)
    if [ -n "$stock" ]; then
        args="$args $pkg=$stock"
    else
        echo "No stock version of $pkg found, left as it is." >&2
    fi
done
[ -n "$args" ] && apt-get install -y --allow-downgrades $args

apt-get autoremove --purge -y
echo "Done. Log out and back in."
