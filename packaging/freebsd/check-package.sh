#!/bin/sh
# LM4BSD BEGIN ADDITION — Run one installation or upgrade on a fresh machine.
set -eu
workspace=$PWD
scripts=$workspace/packaging/freebsd
. "$scripts/release.conf"
. "$scripts/ports-branch.sh"
select_ports_branch "$1"
start=$2
abi=$(pkg config ABI | tr : -)
candidate="libremerge-$package_version-$abi.pkg"
system_menu=/usr/local/share/kio/servicemenus/libremerge.desktop
pw useradd -n lmtest -m -s /bin/sh

if pkg info -e libremerge || test -e /usr/local/bin/libremerge; then
  echo "Expected a machine without LibreMerge." >&2
  exit 1
fi
cd "$workspace/packages/release"
sha256sum -c ../package.sha256
built_with=$(cat ../qt-version.txt)
echo "Testing $candidate built with Qt $built_with on $ports_branch, starting with $start."

if [ "$start" != fresh ]; then
  cd "$workspace/packages/previous"
  pkg install -y "./libremerge-$start-$abi.pkg"
  test "$(pkg query '%v' libremerge)" = "$start"
  test -f /usr/local/share/applications/libremerge.desktop
  if [ "$start" = 1.7.0_1 ]; then
    test -x "$system_menu"
  else
    test ! -e "$system_menu"
  fi
  check_ports_packages
  qt_before=$(pkg query '%v' qt6-base)
  # A broken installation must still be upgradable. Record the loader's
  # diagnostic before replacing it, but fail on unrelated launch errors.
  if su lmtest -c 'QT_QPA_PLATFORM=offscreen /usr/local/bin/libremerge --help' > old-help.txt 2>&1; then
    grep -F 'Usage: libremerge ' old-help.txt
    echo "LibreMerge $start started with Qt $qt_before."
  else
    cat old-help.txt
    grep -Eq 'version Qt_6\.[0-9]+ required by .*libremerge not found' old-help.txt
    echo "Reproduced the Qt startup failure for $start with Qt $qt_before."
  fi
  su lmtest -c 'mkdir -p ~/.config/LibreMerge && printf "[Appearance]\nTheme=dark\n" > ~/.config/LibreMerge/LibreMerge.conf'
  cd "$workspace/packages/release"
fi

pkg install -y "./$candidate"
test "$(pkg query '%v' libremerge)" = "$package_version"
test ! -e "$system_menu"
pkg check -dns libremerge
check_ports_packages
qt_after=$(pkg query '%v' qt6-base)
if [ "$start" != fresh ]; then
  test "$qt_after" = "$qt_before"
  su lmtest -c 'printf "[Appearance]\nTheme=dark\n" | cmp - ~/.config/LibreMerge/LibreMerge.conf'
  echo "The upgrade preserved Qt $qt_after and the saved appearance preference."
fi
version=$(su lmtest -c 'QT_QPA_PLATFORM=offscreen /usr/local/bin/libremerge --version')
echo "$version"
test "$version" = "LibreMerge ${package_version%_*}"

pkg install -y bash xorg-vfbserver dejavu
test "$(pkg query '%v' qt6-base)" = "$qt_after"
su lmtest -c "sh '$scripts/check-installed.sh' '$workspace/packaging/run_selftests.sh'"
printf 'LibreMerge %s passed on %s with Qt %s (built with Qt %s, starting with %s).\n' \
  "$package_version" "$ports_branch" "$qt_after" "$built_with" "$start" > "$workspace/tested-packages.txt"
# LM4BSD END
