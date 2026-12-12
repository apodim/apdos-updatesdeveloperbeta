#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

DIST_DIR="dists/stable/main/binary-amd64"
RELEASE_DIR="dists/stable"

dpkg-scanpackages --multiversion pool/main /dev/null > "${DIST_DIR}/Packages"
gzip -9c "${DIST_DIR}/Packages" > "${DIST_DIR}/Packages.gz"

cd "${RELEASE_DIR}"
apt-ftparchive \
  -o APT::FTPArchive::Release::Origin="apdOS Developer Beta" \
  -o APT::FTPArchive::Release::Label="apdOS Developer Beta" \
  -o APT::FTPArchive::Release::Suite="stable" \
  -o APT::FTPArchive::Release::Codename="stable" \
  -o APT::FTPArchive::Release::Architectures="amd64 all" \
  -o APT::FTPArchive::Release::Components="main" \
  release . > Release

rm -f InRelease Release.gpg
gpg --batch --yes -u apdos-beta@qsoftvirtual.top --clearsign --output InRelease Release
gpg --batch --yes -u apdos-beta@qsoftvirtual.top --detach-sign --armor --output Release.gpg Release

cd - >/dev/null

git add pool/ dists/ publish.sh
git commit -m "Publish apdos-updatesdeveloperbeta packages" || true
git push -u origin main
