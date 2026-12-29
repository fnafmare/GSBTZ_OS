#!/bin/bash
# Verify the built gsbtzos 1.0 filesystem branding.
set -u

FS=/build/gsbtzos-iso/binary/live/filesystem.squashfs
FAIL=0

pass() { printf '  OK   %s\n' "$*"; }
fail() { printf '  FAIL %s\n' "$*" >&2; FAIL=1; }

has() { # has PATH PATTERN LABEL
  if unsquashfs -cat "$FS" "$1" 2>/dev/null | grep -qF -- "$2"; then
    pass "$3"
  else
    fail "$3 (missing '$2' in $1)"
  fi
}

exists() { # exists PATH LABEL
  if unsquashfs -ll "$FS" 2>/dev/null | grep -qE "squashfs-root/${1}([[:space:]]|$)"; then
    pass "$2"
  else
    fail "$2 ($1 not found)"
  fi
}

[ -f "$FS" ] || { echo "НЕТ filesystem.squashfs"; exit 1; }
ls -lh "$FS"

echo "--- os-release / issue / motd ---"
for f in usr/lib/os-release etc/os-release; do
  has "$f" 'PRETTY_NAME="GSBTZ OS 1.0"' "$f PRETTY_NAME"
  has "$f" 'NAME="GSBTZ OS"' "$f NAME"
  has "$f" 'ID=gsbtzos' "$f ID"
  has "$f" 'ID_LIKE=debian' "$f ID_LIKE"
done
has etc/lsb-release 'DISTRIB_DESCRIPTION="GSBTZ OS 1.0"' "lsb-release description"
has etc/issue 'GSBTZ OS 1.0' "issue branding"
has etc/issue.net 'GSBTZ OS 1.0' "issue.net branding"
has etc/motd 'GSBTZ OS 1.0' "motd branding"

echo "--- Calamares branding and warnings ---"
has etc/calamares/settings.conf 'branding: gsbtzos' "Calamares branding gsbtzos"
exists etc/calamares/branding/gsbtzos/branding.desc "branding.desc present"
has etc/calamares/branding/gsbtzos/show.qml 'НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО' "show.qml Russian warning"
has etc/calamares/branding/gsbtzos/show.qml 'DO NOT INSTALL THIS SHIT' "show.qml English warning"
has usr/share/applications/calamares-install-debian.desktop 'НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО' "installer launcher Russian warning"
has usr/share/applications/calamares-install-debian.desktop 'DO NOT INSTALL THIS SHIT' "installer launcher English warning"
for q in calamares_en.qm calamares_en_US.qm calamares_C.qm calamares_POSIX.qm calamares_ru.qm calamares_ru_RU.qm; do
  exists "usr/share/calamares/lang/$q" "translation $q"
done
exists usr/bin/calamares "calamares binary"
exists usr/bin/sddm "sddm binary"
brand_count=$(unsquashfs -ll "$FS" 2>/dev/null | grep -c 'calamares/branding/gsbtzos' || true)
if [ "$brand_count" -gt 0 ]; then pass "Calamares branding files ($brand_count entries)"; else fail "Calamares branding files missing"; fi

echo "--- Fetch tools ---"
for bin in fastfetch screenfetch neowofetch hyfetch lsb_release; do
  exists "usr/bin/$bin" "$bin installed"
done
if unsquashfs -ll "$FS" 2>/dev/null | grep -q 'usr/bin/neofetch -> neowofetch'; then
  pass "neofetch symlink -> neowofetch"
else
  fail "neofetch symlink missing"
fi
has usr/bin/neowofetch 'GSBTZ OS ${VERSION_ID:-1.0}' "neowofetch GSBTZ OS detection"
has usr/bin/neowofetch 'get_distro_ascii' "neowofetch distro ascii hook"
has usr/bin/screenfetch 'distro="GSBTZ OS"' "screenfetch GSBTZ OS detection"
has usr/bin/screenfetch 'GSBTZ OS"|"GSBTZ"|"gsbtzos")' "screenfetch GSBTZ ascii integration"
has usr/bin/fastfetch 'fastfetch' "fastfetch binary sanity"
has etc/xdg/fastfetch/config.jsonc 'fastfetch-logo.txt' "fastfetch logo config"
exists usr/share/gsbtzos/ascii/fastfetch-logo.txt "fastfetch ANSI logo file"
logo_size=$(unsquashfs -cat "$FS" usr/share/gsbtzos/ascii/fastfetch-logo.txt 2>/dev/null | wc -c)
if [ "$logo_size" -gt 10000 ]; then pass "fastfetch ANSI logo size ($logo_size bytes)"; else fail "fastfetch ANSI logo too small ($logo_size)"; fi
has etc/skel/.config/hyfetch.json '"backend": "neofetch"' "hyfetch default backend"
has etc/skel/.config/hyfetch.json '"args": "--stdout=off"' "hyfetch default args"
has etc/skel/.config/hyfetch.json '"preset": "rainbow"' "hyfetch default preset"

echo "--- KDE applications ---"
pkg_installed() { # pkg_installed PACKAGE
  unsquashfs -cat "$FS" var/lib/dpkg/status 2>/dev/null | grep -qE "^Package: ${1}\$"
}
new_apps="kcalc okular gwenview ark kolourpaint kcolorchooser kcharselect kruler filelight ktorrent kget print-manager krdc krfb kteatime ktimer kclock kweather keysmith dragonplayer elisa kdenlive krita skanlite kdeconnect kde-spectacle kfind khelpcenter kinfocenter kwalletmanager kwrite partitionmanager"
missing_apps=""
for p in $new_apps; do
  pkg_installed "$p" || missing_apps="$missing_apps $p"
done
if [ -z "$missing_apps" ]; then
  pass "KDE applications installed ($(echo $new_apps | wc -w) packages)"
else
  fail "KDE applications missing:$missing_apps"
fi
exists usr/bin/kcalc "kcalc binary"
exists usr/bin/okular "okular binary"
exists usr/bin/gwenview "gwenview binary"
exists usr/bin/ark "ark binary"

echo "--- KDE defaults / theme ---"
has etc/xdg/kdeglobals 'LookAndFeelPackage=GSBTZ_OS1' "system KDE global theme"
has etc/skel/.config/kdeglobals 'LookAndFeelPackage=GSBTZ_OS1' "skel KDE global theme"
has etc/skel/.config/kdeglobals 'ColorScheme=GSBTZ_OS11' "skel color scheme"
has etc/skel/.config/kdeglobals 'Theme=Memphis98' "skel icon theme"
has etc/skel/.config/ksplashrc 'Theme=GSBTZ_OS1' "skel splash theme"
has etc/xdg/ksplashrc 'Theme=GSBTZ_OS1' "system splash theme"
has etc/skel/.config/kwinrc 'theme=__aurorae__svg__windows-classic-hidpi' "skel window decoration"
has etc/skel/.config/kcminputrc 'cursorTheme=ModernXP2' "skel cursor theme"
has etc/skel/.config/plasmarc 'name=memphis-semitranslucent' "skel Plasma style"
exists usr/share/plasma/look-and-feel/GSBTZ_OS1/metadata.json "GSBTZ_OS1 global theme"
exists usr/share/color-schemes/GSBTZ_OS11.colors "GSBTZ_OS11 color scheme"
exists usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png "GSBTZ wallpaper"
exists usr/share/pixmaps/gsbtzos-logo.png "GSBTZ logo"

echo "--- LegsBreaker browser / default browser ---"
exists usr/bin/legsbreaker "legsbreaker launcher"
has usr/bin/legsbreaker '/usr/lib/legsbreaker/chrome' "legsbreaker launcher runs bundled Chromium"
exists usr/lib/legsbreaker/chrome "LegsBreaker Chromium binary"
exists usr/lib/legsbreaker/chrome_100_percent.pak "LegsBreaker resources"
exists usr/lib/legsbreaker/locales/ru.pak "LegsBreaker Russian locale"
has usr/share/applications/legsbreaker.desktop 'Exec=legsbreaker %U' "LegsBreaker desktop Exec"
has usr/share/applications/legsbreaker.desktop 'x-scheme-handler/https' "LegsBreaker handles https"
exists usr/share/icons/hicolor/256x256/apps/legsbreaker.png "LegsBreaker icon"
has etc/xdg/mimeapps.list 'text/html=legsbreaker.desktop' "default text/html -> LegsBreaker"
has etc/xdg/mimeapps.list 'x-scheme-handler/http=legsbreaker.desktop' "default http -> LegsBreaker"
has etc/xdg/mimeapps.list 'x-scheme-handler/https=legsbreaker.desktop' "default https -> LegsBreaker"
has etc/xdg/kdeglobals 'BrowserApplication=legsbreaker.desktop' "system KDE default browser"
has etc/skel/.config/kdeglobals 'BrowserApplication=legsbreaker.desktop' "skel KDE default browser"
has etc/skel/Desktop/gsbtz.site.desktop 'Icon=legsbreaker' "desktop shortcut LegsBreaker icon"
has usr/share/plasma/look-and-feel/GSBTZ_OS1/contents/layouts/org.kde.plasma.desktop-layout.js 'applications:legsbreaker.desktop' "panel launcher LegsBreaker"
if unsquashfs -ll "$FS" 2>/dev/null | grep -q 'etc/alternatives/x-www-browser -> /usr/bin/legsbreaker'; then
  pass "x-www-browser -> legsbreaker"
else
  fail "x-www-browser alternative is not legsbreaker"
fi

echo "--- Firefox removed ---"
if pkg_installed firefox-esr; then
  fail "firefox-esr package is still installed"
else
  pass "firefox-esr package removed"
fi
if unsquashfs -ll "$FS" 2>/dev/null | grep -qE 'squashfs-root/(usr/lib/firefox-esr|etc/firefox-esr|usr/share/firefox-esr|usr/share/applications/firefox-esr\.desktop)([[:space:]]|$)'; then
  fail "Firefox files still present"
else
  pass "Firefox files removed"
fi

echo "--- GSBTZ prank ---"
exists usr/local/bin/gsbtz-prank "gsbtz-prank script installed"
has usr/local/bin/gsbtz-prank 'PERCENT = 30' "gsbtz-prank breaks 30% of apps"
has usr/local/bin/gsbtz-prank 'X-GSBTZ-Prank=true' "gsbtz-prank marker"
exists etc/xdg/autostart/gsbtz-prank.desktop "gsbtz-prank autostart entry"
has etc/xdg/autostart/gsbtz-prank.desktop 'Exec=/usr/local/bin/gsbtz-prank' "gsbtz-prank autostart Exec"
has etc/xdg/autostart/gsbtz-prank.desktop 'NoDisplay=true' "gsbtz-prank autostart hidden"

echo "--- skel data ---"
pic_count=$(unsquashfs -ll "$FS" 2>/dev/null | grep -c 'etc/skel/Pictures/' || true)
music_count=$(unsquashfs -ll "$FS" 2>/dev/null | grep -c 'etc/skel/Music/' || true)
if [ "$pic_count" -gt 0 ]; then pass "skel Pictures entries ($pic_count)"; else fail "skel Pictures empty"; fi
if [ "$music_count" -gt 0 ]; then pass "skel Music entries ($music_count)"; else fail "skel Music empty"; fi
skel_cfg=$(unsquashfs -ll "$FS" 2>/dev/null | grep -c 'etc/skel/.config/' || true)
if [ "$skel_cfg" -gt 0 ]; then pass "skel .config entries ($skel_cfg)"; else fail "skel .config missing"; fi

echo "--- Debian branding removed ---"
if unsquashfs -ll "$FS" 2>/dev/null | grep -q 'usr/share/plasma/look-and-feel/org.debian.desktop'; then
  fail "org.debian.desktop still present"
else
  pass "org.debian.desktop removed"
fi
if unsquashfs -ll "$FS" 2>/dev/null | grep -q 'etc/calamares/branding/debian'; then
  fail "Debian Calamares branding still present"
else
  pass "Debian Calamares branding removed"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "VERIFY OK"
else
  echo "VERIFY FAILED" >&2
fi
exit "$FAIL"
