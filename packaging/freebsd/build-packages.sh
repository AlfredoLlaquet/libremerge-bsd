#!/bin/sh
# LM4BSD BEGIN ADDITION — Build once for each FreeBSD major version with Quarterly.
set -eu
workspace=$PWD
scripts=$workspace/packaging/freebsd
. "$scripts/release.conf"
. "$scripts/ports-branch.sh"
select_ports_branch quarterly
pkg install -y git cmake qt6-base qt6-svg qt6-imageformats qt6-translations \
  poco boost-libs icu re2c lemon googletest python3
check_ports_packages
out=$workspace/out
src=/home/lmbuild/libremerge-bsd
pw useradd -n lmbuild -m -s /bin/sh
cp -R "$workspace" "$src"
chown -R lmbuild:lmbuild "$src"
mkdir -p "$out/release"
printf '%s\n' "$expected_qt" > "$out/qt-version.txt"
cd "$src"

abi=$(pkg config ABI | tr : -)

test "$(su lmbuild -c 'git rev-parse HEAD')" = "$GITHUB_SHA"
su lmbuild -c '
  set -eu
  cmake -S . -B build -G "Unix Makefiles" -DCMAKE_MAKE_PROGRAM=/usr/bin/make \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
  make -C build -j2
'
# Stage the upgrade check before root creates CMake’s installation manifest.
# A source upgrade must leave a locally edited Dolphin action alone.
su lmbuild -c '
  set -eu
  stage=$(mktemp -d)
  menu="$stage/usr/local/share/kio/servicemenus/libremerge.desktop"
  mkdir -p "$(dirname "$menu")"
  git show v1.7.0-bsd.1:packaging/linux/libremerge-servicemenu.desktop > "$menu"
  DESTDIR="$stage" cmake --install build
  test ! -e "$menu"
  echo "Local command" > "$menu"
  DESTDIR="$stage" cmake --install build
  echo "Local command" | cmp - "$menu"
  rm -rf "$stage"
'
make -C build install
python3 "$scripts/package.py" build "$package_version" "$out/release"
(cd "$out/release" && sha256sum *.pkg > ../package.sha256)

if [ "$abi" = FreeBSD-15-amd64 ]; then
  # Supply the exact checkout and the verified grammar sources used by CMake.
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  prefix="libremerge-$package_version"
  git -c safe.directory="$src" archive --prefix="$prefix/" -o "$work/source.tar" "$GITHUB_SHA"
  mkdir "$work/$prefix"
  cp -R build/_deps/tree-sitter-archives "$work/$prefix/distfiles"
  tar -rf "$work/source.tar" -C "$work" "$prefix/distfiles"
  gzip -nc "$work/source.tar" > "$out/release/$prefix-source.tar.gz"
fi

freebsd-version -u > "$out/userland.txt"
freebsd-version -r > "$out/kernel.txt"
pkg install -y bash xorg-vfbserver dejavu
su lmbuild -c "sh '$scripts/check-installed.sh' '$src/packaging/run_selftests.sh' '$src/build'"
# LM4BSD END
