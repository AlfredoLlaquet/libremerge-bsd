# LM4BSD BEGIN ADDITION — Use only in a disposable FreeBSD release machine.
# The standard build image switches to Latest even on a FreeBSD release.
# Select the ports repository separately from the base system and kernel modules.
select_ports_branch() {
  case "$1" in
    quarterly|latest) ports_branch=$1 ;;
    *) echo "Choose quarterly or latest." >&2; exit 1 ;;
  esac
  case "$(freebsd-version -u)" in
    14.*) ports_repository=FreeBSD ;;
    15.*) ports_repository=FreeBSD-ports ;;
    *) echo "Check the ports repository name for this FreeBSD release." >&2; exit 1 ;;
  esac

  if pkg info -e qt6-base; then
    echo "The release machine must start without Qt installed." >&2
    exit 1
  fi
  mkdir -p /usr/local/etc/pkg/repos
  printf '%s: { url: "pkg+https://pkg.FreeBSD.org/${ABI}/%s" }\n' \
    "$ports_repository" "$ports_branch" > /usr/local/etc/pkg/repos/LibreMerge.conf
  pkg -vv | grep -F "/$ports_branch"
  pkg update -f -r "$ports_repository"
  expected_qt=$(pkg rquery -U -r "$ports_repository" '%v' qt6-base)
  test -n "$expected_qt"
  echo "The $ports_branch catalog offers qt6-base $expected_qt."
}

check_ports_packages() {
  for package in qt6-base qt6-svg qt6-imageformats qt6-translations poco icu; do
    installed=$(pkg query '%v' "$package")
    available=$(pkg rquery -U -r "$ports_repository" '%v' "$package")
    echo "$package installed at $installed, $ports_branch offers $available."
    test -n "$installed" && test "$installed" = "$available" || return 1
  done
  test "$(pkg query '%v' qt6-base)" = "$expected_qt"
}
# LM4BSD END
