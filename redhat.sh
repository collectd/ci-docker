#!/bin/sh -e

if command -v dnf >/dev/null 2>&1; then
  PKG_MGR=dnf
else
  PKG_MGR=yum
fi

INSTALL_OPTS=""
if [ "${DISTRO:-}" = "centos9" ] || grep -q 'CentOS Stream release 9' /etc/redhat-release 2>/dev/null; then
  "${PKG_MGR}" -y install epel-release yum-utils centos-release-opstools 'dnf-command(config-manager)'
  "${PKG_MGR}" config-manager --set-enabled crb
  "${PKG_MGR}" repolist
  INSTALL_OPTS="--allowerasing"
fi

"${PKG_MGR}" -y update

mkdir -p /expected-plugins
if ls /var/lib/ci-config/*/expected-plugins >/dev/null 2>&1; then
  grep -h -v -E '^[[:space:]]*($|#)' /var/lib/ci-config/*/expected-plugins | sort -u > /expected-plugins/supported-plugins
fi

grep -h -v -E '^[[:space:]]*($|#)' /var/lib/ci-config/*/packages | sort -u | xargs "${PKG_MGR}" -y install ${INSTALL_OPTS}

"${PKG_MGR}" -y clean all
