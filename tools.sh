#!/usr/bin/bash
#
# Installs tools that aren't Debian packages. This runs as root while the image is built,
# after the packages are installed. Install to /usr/local or /opt, so that the agents can
# use the tools.
#
# To use your own version, copy this file to tools.local.sh and edit that. build.sh then uses
# it instead of this file, and Git ignores it. If it is empty, no extra tools are installed.

set -euxo pipefail

# Hugo static site generator. When changing the version, also update the checksum, from
# hugo_<version>_checksums.txt on the Hugo release page.
HUGO_VERSION=0.172.0
HUGO_SHA256=6c945801f805c730c37dfc6ab98a06f98bd75f105bb5f9d8ce8ad4c1b7f15034

archive="hugo_extended_${HUGO_VERSION}_linux-amd64.tar.gz"
release_url="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}"
curl -fsSLo "/tmp/${archive}" "${release_url}/${archive}"
echo "${HUGO_SHA256}  /tmp/${archive}" | sha256sum -c -
tar -xz --no-same-owner -C /usr/local/bin -f "/tmp/${archive}" hugo
rm -f "/tmp/${archive}"
