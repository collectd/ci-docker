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

DEBIAN_FRONTEND=noninteractive
readonly DEBIAN_FRONTEND
export DEBIAN_FRONTEND

apt-get -y update

ARCH="$(dpkg --print-architecture)"
readonly ARCH

# config_files prints the paths of the shared and distro specific config files
# called "$1", plus their architecture specific variants, e.g. "packages.amd64".
config_files() {
  for f in /var/lib/ci-config/*/"$1" /var/lib/ci-config/*/"$1.${ARCH}"; do
    if [ -f "${f}" ]; then
      echo "${f}"
    fi
  done
}

mkdir -p /expected-plugins
plugin_files="$(config_files expected-plugins)"
if [ -n "${plugin_files}" ]; then
  grep -h -v -E '^[[:space:]]*($|#)' ${plugin_files} | sort -u > /expected-plugins/supported-plugins
fi

grep -h -v -E '^[[:space:]]*($|#)' $(config_files packages) | sort -u | xargs apt-get -y install

apt-get -y clean
