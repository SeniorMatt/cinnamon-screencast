#!/bin/sh
# Builds the two small .deb files and the signed apt repository in docs/.
# Needs dpkg-deb, apt-utils and gpg; the signing key lives outside the repo.
set -e
cd "$(dirname "$0")"
GNUPGHOME=${GNUPGHOME:-$HOME/.local/share/cinnamon-screencast-key}
export GNUPGHOME
mkdir -p docs/pool/main docs/dists/stable/main/binary-amd64
chmod 755 pkg/fix/DEBIAN pkg/repo/DEBIAN
dpkg-deb --root-owner-group -Zxz -b pkg/fix docs/pool/main/cinnamon-screencast-fix_1.0_all.deb
dpkg-deb --root-owner-group -Zxz -b pkg/repo docs/pool/main/cinnamon-screencast-repo_1.0_all.deb
cd docs
apt-ftparchive packages pool > dists/stable/main/binary-amd64/Packages
gzip -9kf dists/stable/main/binary-amd64/Packages
apt-ftparchive -o APT::FTPArchive::Release::Origin=seniormatt.github.io \
    -o APT::FTPArchive::Release::Suite=stable -o APT::FTPArchive::Release::Codename=stable \
    -o APT::FTPArchive::Release::Architectures=amd64 -o APT::FTPArchive::Release::Components=main \
    release dists/stable > dists/stable/Release
gpg --batch --yes --pinentry-mode loopback --passphrase '' -abs -o dists/stable/Release.gpg dists/stable/Release
gpg --batch --yes --pinentry-mode loopback --passphrase '' --clearsign -o dists/stable/InRelease dists/stable/Release
cp pool/main/cinnamon-screencast-repo_1.0_all.deb cinnamon-screencast-repo.deb
