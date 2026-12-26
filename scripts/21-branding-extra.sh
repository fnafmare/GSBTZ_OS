#!/bin/bash
# Extra gsbtzos branding: theme previews, vector logos, vendor emblems,
# installed-system GRUB background and live boot menu splashes.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INC="$ROOT/gsbtzos-iso/config/includes.chroot_after_packages"
BUILD="$ROOT/gsbtzos-iso"
TMP="$ROOT/theme-build"
VEC="$TMP/vector"

WALL="$INC/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png"
BADGE="$TMP/badge-256.png"
TRIM="$TMP/logo-trim.png"

log() { printf '\n==> %s\n' "$*"; }

[ -f "$WALL" ] || { echo "wallpaper missing: $WALL" >&2; exit 1; }
[ -f "$BADGE" ] || { echo "badge missing: $BADGE" >&2; exit 1; }
[ -f "$TRIM" ] || { echo "trimmed logo missing: $TRIM" >&2; exit 1; }

mkdir -p "$VEC" "$BUILD/config/branding" "$TMP/preview"

# ---------------------------------------------------------------------------
# 1. Vector logo (real SVG, traced from the source PNG)
# ---------------------------------------------------------------------------
log "Tracing the logo into a scalable SVG"
magick "$TRIM" -alpha extract -threshold 50% -negate "$VEC/logo-mask.pbm"
potrace -s -o "$VEC/logo-trace.svg" "$VEC/logo-mask.pbm"

python3 - "$VEC/logo-trace.svg" "$VEC/logo-paths.txt" <<'PY'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src).read()
m = re.search(r'(<g transform="translate\(0\.000000,880\.000000\).*?</g>)', s, re.S)
if m:
    block = m.group(1).replace('fill="#000000"', 'fill="#ffffff"')
else:
    paths = re.findall(r'<path[^>]*d="([^"]+)"', s)
    if not paths:
        raise SystemExit('potrace produced no path')
    block = ''.join('<path d="%s" fill="#ffffff"/>' % d for d in paths)
open(dst, 'w').write(block)
PY

python3 - "$VEC/logo-paths.txt" "$VEC" <<'PY'
import sys
block = open(sys.argv[1]).read()
out = sys.argv[2]

badge = f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
  <rect x="8" y="8" width="240" height="240" rx="36" fill="#0b1b2b"/>
  <g transform="translate(42,40) scale(0.2)">
{block}
  </g>
</svg>
'''

white = f'''<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256">
  <g transform="translate(42,40) scale(0.2)">
{block}
  </g>
</svg>
'''

def lockup(width, text):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="256" viewBox="0 0 {width} 256">
  <rect x="4" y="4" width="{width - 8}" height="248" rx="28" fill="#0b1b2b"/>
  <rect x="20" y="38" width="180" height="180" rx="25" fill="#0b1b2b"/>
  <g transform="translate(50,66) scale(0.14)">
{block}
  </g>
  <text x="215" y="160" font-family="DejaVu Sans" font-weight="bold" font-size="76" fill="#ffffff">{text}</text>
</svg>
'''

open(f'{out}/logo.svg', 'w').write(badge)
open(f'{out}/logo-white.svg', 'w').write(white)
open(f'{out}/logo-text.svg', 'w').write(lockup(581, 'gsbtzos'))
open(f'{out}/logo-text-version.svg', 'w').write(lockup(759, 'gsbtzos 1.0'))
PY

# ---------------------------------------------------------------------------
# 2. Theme previews (desktop mock-up instead of the old dialog screenshot)
# ---------------------------------------------------------------------------
log "Rendering GSBTZ_OS1 previews"
magick "$WALL" -resize 1920x1200^ -gravity center -extent 1920x1200 \
  -fill black -colorize 12 "$TMP/preview/base.png"
magick "$TMP/preview/base.png" \
  -fill 'rgba(11,27,43,0.82)' -draw 'rectangle 0,0 1919,38' \
  -fill '#013eff' -draw 'rectangle 0,38 1919,39' \
  \( "$BADGE" -resize 28x28 \) -geometry +8+5 -composite \
  -fill '#4a6a8a' -draw 'rectangle 48,8 49,30' \
  -fill '#d0d0d0' -draw 'circle 1608,19 1614,19' \
  -draw 'circle 1632,19 1638,19' -draw 'circle 1656,19 1662,19' \
  -font DejaVu-Sans-Bold -pointsize 14 -fill white \
  -gravity northwest -annotate +1780+7 '17:41' \
  -font DejaVu-Sans -pointsize 9 -fill '#b0c4d8' \
  -gravity northwest -annotate +1770+24 '22.11.2026' \
  "$TMP/preview/step1.png"
magick "$TMP/preview/step1.png" \
  -fill 'rgba(0,0,0,0.45)' -draw 'rectangle 412,232 1532,932' \
  -fill '#0a246a' -draw 'rectangle 400,220 1519,919' \
  \( -size 32x1112 gradient:'#000080-#1084d0' -rotate 90 \) \
  -geometry +404+224 -composite \
  -font DejaVu-Sans-Bold -pointsize 14 -fill white \
  -gravity northwest -annotate +416+231 'GSBTZ_OS1 — System Settings' \
  -fill '#c0c0c0' -draw 'rectangle 1440,229 1462,251' \
  -draw 'rectangle 1464,229 1486,251' -draw 'rectangle 1488,229 1510,251' \
  -fill '#202020' -font DejaVu-Sans-Bold -pointsize 14 \
  -gravity northwest -annotate +1447+232 '_' \
  -annotate +1471+232 '□' -annotate +1495+232 '×' \
  -fill '#1b1b1b' -draw 'rectangle 404,256 1515,915' \
  -fill '#2a2a2a' -draw 'rectangle 404,256 1515,282' \
  -font DejaVu-Sans -pointsize 11 -fill '#e0e0e0' \
  -gravity northwest -annotate +416+263 'File    Edit    View    Help' \
  -fill '#232323' -draw 'rectangle 404,282 624,915' \
  -fill '#2f4f6f' -draw 'rectangle 404,292 624,316' \
  -font DejaVu-Sans -pointsize 11 -fill white \
  -gravity northwest -annotate +420+297 'Appearance' \
  -fill '#c0c0c0' -annotate +420+330 'Workspace' \
  -annotate +420+360 'Personalization' -annotate +420+390 'Hardware' \
  -annotate +420+420 'Network' -annotate +420+450 'Security' \
  -font DejaVu-Sans-Bold -pointsize 18 -fill white \
  -gravity northwest -annotate +648+300 'Global Theme' \
  -font DejaVu-Sans -pointsize 11 -fill '#b0b0b0' \
  -gravity northwest -annotate +648+330 'gsbtzos 1.0 default desktop' \
  -fill '#3a5a7a' -draw 'rectangle 680,560 1460,561' \
  \( "$BADGE" -resize 180x180 \) -geometry +979+370 -composite \
  -font DejaVu-Sans-Bold -pointsize 28 -fill white \
  -gravity northwest -annotate +1000+580 'GSBTZ_OS1' \
  -font DejaVu-Sans -pointsize 13 -fill '#9fc7e8' \
  -gravity northwest -annotate +948+620 \
  'Windows Classic · Memphis98 · ModernXP2' \
  "$TMP/preview/full.png"

PREVIEWS="$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1/contents/previews"
install -d "$PREVIEWS"
magick "$TMP/preview/full.png" -resize 512x320 "$PREVIEWS/preview.png"
magick "$TMP/preview/full.png" -quality 90 "$PREVIEWS/fullscreenpreview.jpg"

# ---------------------------------------------------------------------------
# 3. Vendor emblems and scalable desktop-base logos
# ---------------------------------------------------------------------------
log "Installing vector logos and vendor emblems"
install -d \
  "$INC/usr/share/icons/hicolor/scalable/apps" \
  "$INC/usr/share/icons/desktop-base/64x64/emblems" \
  "$INC/usr/share/icons/desktop-base/128x128/emblems" \
  "$INC/usr/share/icons/desktop-base/256x256/emblems" \
  "$INC/usr/share/icons/desktop-base/scalable/emblems" \
  "$INC/usr/share/desktop-base/debian-logos"

cp "$VEC/logo.svg" "$INC/usr/share/icons/hicolor/scalable/apps/gsbtzos-logo.svg"
cp "$VEC/logo.svg" "$INC/usr/share/desktop-base/debian-logos/logo.svg"
cp "$VEC/logo-text.svg" "$INC/usr/share/desktop-base/debian-logos/logo-text.svg"
cp "$VEC/logo-text-version.svg" \
   "$INC/usr/share/desktop-base/debian-logos/logo-text-version.svg"

cp "$VEC/logo.svg" \
   "$INC/usr/share/icons/desktop-base/scalable/emblems/emblem-debian.svg"
cp "$VEC/logo-white.svg" \
   "$INC/usr/share/icons/desktop-base/scalable/emblems/emblem-debian-white.svg"
cp "$VEC/logo-white.svg" \
   "$INC/usr/share/icons/desktop-base/scalable/emblems/emblem-debian-symbolic.svg"

for s in 64 128 256; do
  dir="$INC/usr/share/icons/desktop-base/${s}x${s}/emblems"
  cp "$TMP/badge-${s}.png" "$dir/emblem-debian.png"
  magick "$TMP/logo-white-256.png" -resize "${s}x${s}" \
    "$dir/emblem-debian-white.png"
  cp "$dir/emblem-debian-white.png" "$dir/emblem-debian-symbolic.png"
done

# Replace the remaining Debian swirls shipped in the hicolor icon theme.
for s in 16x16 22x22 24x24 32x32 36x36 48x48 64x64 128x128 256x256; do
  dir="$INC/usr/share/icons/hicolor/$s/emblems"
  install -d "$dir"
  magick "$BADGE" -resize "$s" "$dir/emblem-debian.png"
  magick "$TMP/logo-white-256.png" -resize "$s" \
    "$dir/emblem-debian-white.png"
  cp "$dir/emblem-debian-white.png" "$dir/emblem-debian-symbolic.png"
done
install -d "$INC/usr/share/icons/hicolor/scalable/emblems"
cp "$VEC/logo.svg" \
   "$INC/usr/share/icons/hicolor/scalable/emblems/emblem-debian.svg"
cp "$VEC/logo-white.svg" \
   "$INC/usr/share/icons/hicolor/scalable/emblems/emblem-debian-white.svg"
cp "$VEC/logo-white.svg" \
   "$INC/usr/share/icons/hicolor/scalable/emblems/emblem-debian-symbolic.svg"

# AppStream catalogue icons that carry a Debian emblem.
for dir in "$INC"/var/lib/swcatalog/icons/debian-trixie-main/*; do
  [ -d "$dir" ] || continue
  s=$(basename "$dir")
  for name in debian-logo.png reportbug-gtk_debian-swirl.png \
              gpsman_emblem-debian.png xawtv_emblem-debian.png; do
    magick "$BADGE" -resize "$s" "$dir/$name"
    install -D "$dir/$name" \
      "$INC/usr/share/gsbtzos/swcatalog-icons/$s/$name"
  done
done

# apt-get update downloads the Debian AppStream icon set into
# /var/lib/swcatalog and would overwrite the branding above. Restore it
# after every update, both at build time and on the installed system.
install -d "$INC/usr/local/sbin"
cat > "$INC/usr/local/sbin/gsbtzos-fix-appstream-icons" <<'EOF'
#!/bin/bash
src=/usr/share/gsbtzos/swcatalog-icons
dst=/var/lib/swcatalog/icons/debian-trixie-main
[ -d "$dst" ] || exit 0
for s in 48x48 64x64 128x128; do
  for f in debian-logo.png reportbug-gtk_debian-swirl.png \
           gpsman_emblem-debian.png xawtv_emblem-debian.png; do
    [ -f "$src/$s/$f" ] && cp -f "$src/$s/$f" "$dst/$s/$f"
  done
done
exit 0
EOF
chmod 755 "$INC/usr/local/sbin/gsbtzos-fix-appstream-icons"
install -d "$INC/etc/apt/apt.conf.d"
cat > "$INC/etc/apt/apt.conf.d/99-gsbtzos-icons" <<'EOF'
APT::Update::Post-Invoke { "/usr/local/sbin/gsbtzos-fix-appstream-icons"; };
EOF

# ---------------------------------------------------------------------------
# 4. Boot splash images and installed-system GRUB background
# ---------------------------------------------------------------------------
log "Rendering boot splashes and GRUB backgrounds"
install -d "$INC/usr/share/desktop-base/gsbtzos-theme/grub"
magick "$WALL" -resize 1920x1080^ -gravity center -extent 1920x1080 \
  -blur 0x2 -fill black -colorize 70 \
  \( "$BADGE" -resize 180x180 \) -gravity northwest \
  -geometry +80+80 -composite \
  -font DejaVu-Sans-Bold -pointsize 72 -fill white \
  -gravity northwest -annotate +300+120 'gsbtzos' \
  -font DejaVu-Sans -pointsize 30 -fill '#9fc7e8' \
  -gravity northwest -annotate +304+210 '1.0' \
  "$INC/usr/share/desktop-base/gsbtzos-theme/grub/grub-16x9.png"

magick "$WALL" -resize 1024x768^ -gravity center -extent 1024x768 \
  -blur 0x1.5 -fill black -colorize 70 \
  \( "$BADGE" -resize 110x110 \) -gravity northwest \
  -geometry +50+50 -composite \
  -font DejaVu-Sans-Bold -pointsize 44 -fill white \
  -gravity northwest -annotate +190+75 'gsbtzos' \
  -font DejaVu-Sans -pointsize 18 -fill '#9fc7e8' \
  -gravity northwest -annotate +192+130 '1.0' \
  "$INC/usr/share/desktop-base/gsbtzos-theme/grub/grub-4x3.png"

magick "$WALL" -resize 800x600^ -gravity center -extent 800x600 \
  -blur 0x2 -fill black -colorize 70 \
  \( "$BADGE" -resize 100x100 \) -gravity northwest \
  -geometry +40+40 -composite \
  -font DejaVu-Sans-Bold -pointsize 36 -fill white \
  -gravity northwest -annotate +155+55 'gsbtzos' \
  -font DejaVu-Sans -pointsize 18 -fill '#9fc7e8' \
  -gravity northwest -annotate +157+100 '1.0 — Live system' \
  "$BUILD/config/branding/splash-800x600.png"

magick "$WALL" -resize 640x480^ -gravity center -extent 640x480 \
  -blur 0x2 -fill black -colorize 70 \
  \( "$BADGE" -resize 80x80 \) -gravity northwest \
  -geometry +30+30 -composite \
  -font DejaVu-Sans-Bold -pointsize 28 -fill white \
  -gravity northwest -annotate +122+40 'gsbtzos' \
  -font DejaVu-Sans -pointsize 14 -fill '#9fc7e8' \
  -gravity northwest -annotate +124+76 '1.0 — Live system' \
  "$BUILD/config/branding/splash-640x480.png"

# ---------------------------------------------------------------------------
# 5. Live-build hooks
# ---------------------------------------------------------------------------
log "Writing branding hooks"
cat > "$BUILD/config/hooks/live/0100-branding.hook.chroot" <<'EOF'
#!/bin/bash
set -e

cat > /usr/lib/os-release <<'OSREL'
PRETTY_NAME="GSBTZ OS 1.0"
NAME="GSBTZ OS"
VERSION_ID="1.0"
VERSION="1.0"
VERSION_CODENAME=trixie
ID=gsbtzos
ID_LIKE=debian
HOME_URL="https://gsbtz.site/"
SUPPORT_URL="https://gsbtz.site/"
BUG_REPORT_URL="https://gsbtz.site/"
PRIVACY_POLICY_URL="https://gsbtz.site/"
LOGO=gsbtzos-logo
OSREL
cp -f /usr/lib/os-release /etc/os-release

cat > /etc/lsb-release <<'LSBREL'
DISTRIB_ID="GSBTZ OS"
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=trixie
DISTRIB_DESCRIPTION="GSBTZ OS 1.0"
LSBREL

cat > /etc/issue <<'ISSUE'
GSBTZ OS 1.0 \n \l
ISSUE
echo 'GSBTZ OS 1.0' > /etc/issue.net
cat > /etc/motd <<'MOTD'
Добро пожаловать в GSBTZ OS 1.0!
НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО — ОНО СЛОМАЕТ ВАМ КОМПУТЕР.
Но если всё-таки хотите — выберите хотя бы, куда ставить.
MOTD

if [ -f /etc/default/grub ]; then
  sed -i 's/^GRUB_DISTRIBUTOR=.*/GRUB_DISTRIBUTOR="GSBTZ OS"/' /etc/default/grub
  grep -q '^GRUB_DISTRIBUTOR=' /etc/default/grub || \
    echo 'GRUB_DISTRIBUTOR="GSBTZ OS"' >> /etc/default/grub
else
  cat > /etc/default/grub <<'GRUBCFG'
GRUB_DEFAULT=0
GRUB_TIMEOUT=5
GRUB_DISTRIBUTOR="GSBTZ OS"
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX=""
GRUBCFG
fi
EOF
chmod 755 "$BUILD/config/hooks/live/0100-branding.hook.chroot"

cat > "$BUILD/config/hooks/live/0200-installer-launcher.hook.chroot" <<'EOF'
#!/bin/bash
set -e
F=/usr/share/applications/calamares-install-debian.desktop
cat > "$F" <<'DESKTOP'
[Desktop Entry]
Type=Application
Version=1.0
Name=НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО!
Name[ru]=НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО!
Name[en]=DO NOT INSTALL THIS SHIT!
GenericName=Ломатель компьютера
GenericName[ru]=Ломатель компьютера
GenericName[en]=Computer breaker
Comment=ОНО СЛОМАЕТ ВАМ КОМПУТЕР. Но если хотите — выберите хотя бы, куда ставить. / IT WILL BREAK YOUR COMPUTER. If you still want to — at least choose where to put it.
Comment[ru]=ОНО СЛОМАЕТ ВАМ КОМПУТЕР. Но если хотите — выберите хотя бы, куда ставить.
Comment[en]=IT WILL BREAK YOUR COMPUTER. But if you still want to — at least choose where to put it.
Exec=calamares-install-debian
Keywords=calamares;install;gsbtzos;debian;
Icon=install-debian
Terminal=false
Categories=Qt;System;
StartupWMClass=calamares
StartupNotify=True
DESKTOP
chmod 644 "$F"
EOF
chmod 755 "$BUILD/config/hooks/live/0200-installer-launcher.hook.chroot"

cat > "$BUILD/config/hooks/live/0250-gsbtzos-fetch.hook.chroot" <<'EOF'
#!/bin/bash
set -e

# Brand the installed fetch tools after the packages are installed.
[ -f /usr/bin/neowofetch ] || { echo "neowofetch is not installed" >&2; exit 1; }
[ -f /usr/bin/screenfetch ] || { echo "screenfetch is not installed" >&2; exit 1; }

python3 - <<'PY'
from pathlib import Path

BANNER = [
    " ██████╗ ███████╗██████╗ ████████╗███████╗",
    "██╔════╝ ██╔════╝██╔══██╗╚══██╔══╝╚══███╔╝",
    "██║  ███╗███████╗██████╔╝   ██║     ███╔╝ ",
    "██║   ██║╚════██║██╔══██╗   ██║    ███╔╝  ",
    "╚██████╔╝███████║██████╔╝   ██║   ███████╗",
    " ╚═════╝ ╚══════╝╚═════╝    ╚═╝   ╚══════╝",
]
BANNER = [line.ljust(42) for line in BANNER]

# --- neowofetch ---
p = Path("/usr/bin/neowofetch")
s = p.read_text()
if "grep -q '^ID=gsbtzos' /etc/os-release" not in s:
    old = """        Linux|BSD|MINIX)
            if [[ -f /bedrock/etc/bedrock-release && -z $BEDROCK_RESTRICT ]]; then"""
    new = """        Linux|BSD|MINIX)
            if [[ -f /etc/os-release ]] && grep -q '^ID=gsbtzos' /etc/os-release; then
                . /etc/os-release
                case $distro_shorthand in
                    on|tiny) distro="GSBTZ OS" ;;
                    *)       distro="GSBTZ OS ${VERSION_ID:-1.0}" ;;
                esac
                if [[ ${ascii_distro:-auto} == auto ]]; then
                    ascii_distro="GSBTZ OS"
                    ascii_len=42
                    ascii_lines=6
                fi
            elif [[ -f /bedrock/etc/bedrock-release && -z $BEDROCK_RESTRICT ]]; then"""
    assert s.count(old) == 1, "neowofetch get_distro anchor not found"
    s = s.replace(old, new, 1)

if '        "GSBTZ OS"|"GSBTZ"|"gsbtzos"|"gsbtzos 1.0")' not in s:
    anchor = """get_distro_ascii() {
    # This function gets the distro ascii art and colors.
    #
    # $ascii_distro is the same as $distro.
    case $(trim "$ascii_distro") in
"""
    assert s.count(anchor) == 1, "neowofetch get_distro_ascii anchor not found"
    ascii_lines = "\n".join("${c1}" + line for line in BANNER)
    block = """        "GSBTZ OS"|"GSBTZ"|"gsbtzos"|"gsbtzos 1.0")
            set_colors 6 7 2
            ascii_len=42
            ascii_lines=6
            read -rd '' ascii_data <<'GSBTZEOF'
""" + ascii_lines + """
GSBTZEOF
        ;;

"""
    assert "GSBTZEOF" not in s
    s = s.replace(anchor, anchor + block, 1)
p.write_text(s)

# --- screenfetch ---
p = Path("/usr/bin/screenfetch")
s = p.read_text()
if "# gsbtzos branding" not in s:
    anchor = 'while getopts ":hsu:evVEnLNtlS:A:D:o:c:d:pa:w:C:" flags; do'
    assert s.count(anchor) == 1, "screenfetch getopts anchor not found"
    pre = """# gsbtzos branding
if [[ -f /etc/os-release ]] && grep -q '^ID=gsbtzos' /etc/os-release; then
\tdistro="GSBTZ OS"
\tdistro_release="1.0"
fi


"""
    s = s.replace(anchor, pre + anchor, 1)

old = 'case $distro in\n\t\taldos) distro="ALDOS";;'
if old in s:
    s = s.replace(
        old,
        'case $distro in\n\t\tgsbtz*os|gsbtzos) distro="GSBTZ OS" ;;\n\t\taldos) distro="ALDOS";;',
        1,
    )

old = "\t\t'Debian'|'Ubuntu'|'Mint'"
if old in s:
    s = s.replace(old, "\t\t'Debian'|'GSBTZ OS'|'Ubuntu'|'Mint'", 1)

old = '"OS Elbrus"|"EndeavourOS")'
if old in s:
    s = s.replace(old, '"OS Elbrus"|"EndeavourOS"|"GSBTZ OS")', 1)

if '\t\t"GSBTZ OS"|"GSBTZ"|"gsbtzos")\n' not in s:
    anchor = """\tcase ${myascii} in
\t\t"custom")
\t\t\tsource "$art"
\t\t;;

"""
    assert s.count(anchor) == 1, "screenfetch asciiText anchor not found"
    entry_lines = ['\t\t\t"${c1}' + line + '  %s"' for line in BANNER]
    case_block = """\t\t"GSBTZ OS"|"GSBTZ"|"gsbtzos")
\t\t\tif [[ "$no_color" != "1" ]]; then
\t\t\t\tc1=$(getColor 'light cyan') # Light cyan
\t\t\t\tc2=$(getColor 'white') # White
\t\t\tfi
\t\t\tif [ -n "${my_lcolor}" ]; then c1="${my_lcolor}"; c2="${my_lcolor}"; fi
\t\t\tstartline="0"
\t\t\tlogowidth="44"
\t\t\tfulloutput=(
""" + "\n".join(entry_lines) + """
\t\t\t)
\t\t;;

"""
    s = s.replace(anchor, anchor + case_block, 1)
p.write_text(s)
PY

ln -sf neowofetch /usr/bin/neofetch
if [ -f /usr/share/man/man1/neowofetch.1.gz ]; then
  ln -sf neowofetch.1.gz /usr/share/man/man1/neofetch.1.gz
fi
EOF
chmod 755 "$BUILD/config/hooks/live/0250-gsbtzos-fetch.hook.chroot"

cat > "$BUILD/config/hooks/live/0800-remove-default-themes.hook.chroot" <<'EOF'
#!/bin/bash
set -e

# Remove Debian desktop-base wallpapers, keeping the KDE Breeze wallpaper.
for d in \
  DebianTheme FuturePrototype FuturePrototypeWithLogo Joy JoyInksplat \
  JoyLockScreen Lines LinesLockScreen MoonlightLockScreen SoftWaves \
  SoftWavesLockScreen SpaceFun ceratopsian ceratopsian_wallpaper emerald \
  emerald_wallpaper homeworld homeworld_wallpaper moonlight; do
  rm -rf "/usr/share/wallpapers/$d"
done

# Remove Debian and extra KDE global themes; keep Breeze as a fallback.
rm -rf /usr/share/plasma/look-and-feel/org.debian.desktop
rm -rf /usr/share/plasma/look-and-feel/org.kde.breezedark.desktop
rm -rf /usr/share/plasma/look-and-feel/org.kde.breezetwilight.desktop

# Remove Debian SDDM themes; keep Breeze and gsbtzos.
rm -rf /usr/share/sddm/themes/debian-breeze
rm -rf /usr/share/sddm/themes/debian-theme
update-alternatives --remove sddm-debian-theme \
  /usr/share/sddm/themes/debian-breeze 2>/dev/null || true

# Remove the unused Debian Calamares branding.
rm -rf /etc/calamares/branding/debian
rm -f /etc/calamares/branding/gsbtzos/debian-logo.png

# Remove Debian-branded Plymouth themes; keep joy (rebranded), text, details.
for d in debian-theme spacefun ceratopsian emerald futureprototype homeworld \
         lines moonlight softwaves tribar; do
  rm -rf "/usr/share/plymouth/themes/$d"
done

# Drop the legacy BreezeClassic colour scheme.
rm -f /usr/share/color-schemes/BreezeClassic.colors

# Replace the active desktop-base GRUB background with the gsbtzos one.
ACTIVE_THEME="$(readlink -f /usr/share/desktop-base/active-theme 2>/dev/null || true)"
if [ -n "$ACTIVE_THEME" ] && [ -d "$ACTIVE_THEME/grub" ]; then
  cp -f /usr/share/desktop-base/gsbtzos-theme/grub/grub-16x9.png \
        "$ACTIVE_THEME/grub/grub-16x9.png"
  cp -f /usr/share/desktop-base/gsbtzos-theme/grub/grub-4x3.png \
        "$ACTIVE_THEME/grub/grub-4x3.png"
fi
EOF
chmod 755 "$BUILD/config/hooks/live/0800-remove-default-themes.hook.chroot"

cat > "$BUILD/config/hooks/live/0950-branding.hook.binary" <<'EOF'
#!/bin/bash
set -e

# Brand the live boot menus (syslinux for BIOS, GRUB for UEFI).
cp ../config/branding/splash-800x600.png boot/grub/splash.png
cp ../config/branding/splash-640x480.png isolinux/splash.png

sed -i \
  -e 's/menuentry "Live system (amd64 fail-safe mode)"/menuentry "gsbtzos 1.0 — Live system (failsafe)"/' \
  -e 's/menuentry "Live system (amd64)"/menuentry "gsbtzos 1.0 — Live system"/' \
  boot/grub/grub.cfg

sed -i \
  -e 's/Live system (amd64 fail-safe mode)/gsbtzos 1.0 Live system (failsafe)/' \
  -e 's/Live system (amd64)/gsbtzos 1.0 Live system/' \
  isolinux/live.cfg

sed -i 's/^menu title Boot menu/menu title gsbtzos 1.0/' isolinux/menu.cfg
EOF
chmod 755 "$BUILD/config/hooks/live/0950-branding.hook.binary"

log "Extra branding complete"
