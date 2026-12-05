#!/bin/sh -e

if [ -f /etc/apt/sources.list.d/debian.sources ]; then
  sed -i 's/main$/main contrib non-free/' /etc/apt/sources.list.d/debian.sources
elif [ -f /etc/apt/sources.list ]; then
  sed -i 's/main$/main contrib non-free/' /etc/apt/sources.list
  if [ "${DISTRO:-}" = "ubuntu23.10" ]; then
    sed -i -e 's|archive\.ubuntu\.com|old-releases.ubuntu.com|g' \
           -e 's|security\.ubuntu\.com|old-releases.ubuntu.com|g' /etc/apt/sources.list
  fi
fi

if [ "${DISTRO:-}" = "debian_unstable" ]; then
  echo "deb http://httpredir.debian.org/debian/ experimental main contrib non-free" > /etc/apt/sources.list.d/experimental.list
fi

cat << EOF > /etc/apt/apt.conf.d/50misc-opts
APT::Install-Recommends "0";
APT::Install-Suggests "0";
DPkg::options { "--force-confdef"; };
EOF

export DEBIAN_FRONTEND=noninteractive

apt-get -y update

mkdir -p /expected-plugins
if ls /var/lib/ci-config/*/expected-plugins >/dev/null 2>&1; then
  grep -h -v -E '^[[:space:]]*($|#)' /var/lib/ci-config/*/expected-plugins | sort -u > /expected-plugins/supported-plugins
fi

grep -h -v -E '^[[:space:]]*($|#)' /var/lib/ci-config/*/packages | sort -u | xargs apt-get -y install

apt-get -y clean
