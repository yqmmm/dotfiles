#!/bin/sh
set -eu
cd "$(dirname "$0")"
label=com.yuqianmian.nosleep
helper=/Library/PrivilegedHelperTools/$label
plist=/Library/LaunchDaemons/$label.plist
dir=/private/var/db/$label
cli=/usr/local/bin/nosleep
test "$(uname)" = Darwin
/usr/bin/plutil -lint "$label.plist"
/usr/bin/ruby --disable-gems -c nosleep-helper
if [ -e "$cli" ] && ! grep -q "^helper=$helper$" "$cli"; then
  echo "$cli already exists" >&2
  exit 1
fi
sudo -v
if sudo test -e "$dir/session.json"; then
  echo 'Run nosleep off before reinstalling.' >&2
  exit 1
fi
if sudo launchctl print "system/$label" >/dev/null 2>&1; then
  sudo launchctl bootout "system/$label"
fi
if [ "${1:-}" = uninstall ]; then
  sudo /bin/rm -f "$cli" "$plist" "$helper" "$dir/lock" "$dir/session.json.new"
  if sudo test -d "$dir"; then sudo rmdir "$dir"; fi
  exit 0
fi
if [ ! -d /usr/local/bin ]; then sudo install -d -m 755 -o root -g wheel /usr/local/bin; fi
sudo install -d -m 755 -o root -g wheel "$dir"
sudo install -m 755 -o root -g wheel nosleep-helper "$helper"
sudo install -m 644 -o root -g wheel "$label.plist" "$plist"
sudo launchctl bootstrap system "$plist"
sudo launchctl print "system/$label" >/dev/null
sudo install -m 755 -o root -g wheel nosleep "$cli"
"$cli" status
