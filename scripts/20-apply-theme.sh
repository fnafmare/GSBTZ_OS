#!/bin/bash
# Apply the user's KDE theme, logo, wallpaper, Pictures/Music and browser defaults
# to the gsbtzos live-build includes tree.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INC="$ROOT/gsbtzos-iso/config/includes.chroot_after_packages"
CHROOT="$ROOT/gsbtzos-iso/chroot"
HOST_HOME="${HOST_HOME:-/home/fnafmare}"
TMP="$ROOT/theme-build"

log() { printf '\n==> %s\n' "$*"; }

rm -rf "$TMP"
mkdir -p "$TMP"

# ---------------------------------------------------------------------------
# 1. KDE theme assets
# ---------------------------------------------------------------------------
log "Copying KDE look-and-feel, icons, decoration, cursor and Plasma style"
install -d "$INC/usr/share/plasma/look-and-feel" \
           "$INC/usr/share/plasma/desktoptheme" \
           "$INC/usr/share/plasma/plasmoids" \
           "$INC/usr/share/icons" \
           "$INC/usr/share/aurorae/themes" \
           "$INC/usr/share/color-schemes"

rm -rf "$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1"
cp -a "$HOST_HOME/.local/share/plasma/look-and-feel/GSBTZ_OS1" \
      "$INC/usr/share/plasma/look-and-feel/"

python3 - "$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1/metadata.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
k = d.setdefault('KPlugin', {})
k['Authors'] = [{'Email': '', 'Name': 'gsbtzos'}]
k['Description'] = 'gsbtzos 1.0 — Windows Classic style'
k['License'] = 'GPL-2.0-or-later'
k['Name'] = 'GSBTZ_OS1'
k['Website'] = 'https://gsbtz.site/'
open(p, 'w').write(json.dumps(d, ensure_ascii=False, indent=4) + '\n')
PY

rm -rf "$INC/usr/share/icons/Memphis98" "$INC/usr/share/icons/ModernXP2"
cp -a "$HOST_HOME/.local/share/icons/Memphis98" "$INC/usr/share/icons/"
cp -a "$HOST_HOME/.icons/ModernXP2" "$INC/usr/share/icons/"

rm -rf "$INC/usr/share/aurorae/themes/windows-classic-hidpi"
cp -a "$HOST_HOME/.local/share/aurorae/themes/windows-classic-hidpi" \
      "$INC/usr/share/aurorae/themes/"

rm -rf "$INC/usr/share/plasma/desktoptheme/memphis-semitranslucent"
cp -a "$HOST_HOME/.local/share/plasma/desktoptheme/memphis-semitranslucent" \
      "$INC/usr/share/plasma/desktoptheme/"

rm -rf "$INC/usr/share/plasma/plasmoids/luisbocanegra.panel.colorizer" \
       "$INC/usr/share/plasma/plasmoids/com.github.itayavra.batterywatch"
cp -a "$HOST_HOME/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer" \
      "$INC/usr/share/plasma/plasmoids/"
cp -a "$HOST_HOME/.local/share/plasma/plasmoids/com.github.itayavra.batterywatch" \
      "$INC/usr/share/plasma/plasmoids/"

# The theme references GSBTZ_OS11.colors, which is missing on the host.
# The user chose the dark GSBTZ_OS scheme as the base.
sed -e 's/^ColorScheme=BreezeDark$/ColorScheme=GSBTZ_OS11/' \
    -e 's/^Name=GSBTZ_OS$/Name=GSBTZ_OS11/' \
    "$HOST_HOME/.local/share/color-schemes/GSBTZ_OS.colors" \
    > "$INC/usr/share/color-schemes/GSBTZ_OS11.colors"

# The theme's Plasma style (reactplus) is no longer installed; the available
# Windows-98-style Plasma theme is Memphis Semi-Translucent.
sed -i 's/^name=reactplus$/name=memphis-semitranslucent/' \
    "$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1/contents/defaults"

# ---------------------------------------------------------------------------
# 2. Wallpaper package
# ---------------------------------------------------------------------------
log "Installing wallpaper"
install -d "$INC/usr/share/wallpapers/GSBTZ/contents/images"
cp "$HOST_HOME/Desktop/Temp/Обои.png" \
   "$INC/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png"

cat > "$INC/usr/share/wallpapers/GSBTZ/metadata.json" <<'EOF'
{
    "KPlugin": {
        "Authors": [
            {
                "Name": "gsbtzos"
            }
        ],
        "Id": "GSBTZ",
        "License": "CC-BY-SA-4.0",
        "Name": "gsbtzos",
        "Version": "1.0"
    }
}
EOF

cat > "$INC/usr/share/wallpapers/GSBTZ/metadata.desktop" <<'EOF'
[Desktop Entry]
Name=gsbtzos
X-KDE-PluginInfo-Author=gsbtzos
X-KDE-PluginInfo-License=CC-BY-SA-4.0
X-KDE-PluginInfo-Name=GSBTZ
EOF

magick "$INC/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png" \
  -resize 400x225^ -gravity center -extent 400x225 \
  "$INC/usr/share/wallpapers/GSBTZ/contents/screenshot.png"

# ---------------------------------------------------------------------------
# 3. Logo derivatives
# ---------------------------------------------------------------------------
log "Generating logo assets"
LOGO="$HOST_HOME/Desktop/Temp/Лого.png"
magick "$LOGO" -trim +repage "$TMP/logo-trim.png"

# Dark badge with the white logo, visible on any background.
magick -size 256x256 xc:none \
  -fill '#0b1b2b' -draw 'roundrectangle 8,8 247,247 36,36' \
  \( "$TMP/logo-trim.png" -resize 180x180 \) \
  -gravity center -composite "$TMP/badge-256.png"
for s in 128 64 48; do
  magick "$TMP/badge-256.png" -resize "${s}x${s}" "$TMP/badge-${s}.png"
done

# White transparent logo for dark backgrounds (Calamares sidebar, Plymouth).
magick "$TMP/logo-trim.png" -resize 240x240 -background none \
  -gravity center -extent 256x256 "$TMP/logo-white-256.png"
magick "$TMP/logo-trim.png" -resize 121x150 -background none \
  -gravity center -extent 121x150 "$TMP/logo-white-121x150.png"
magick "$TMP/logo-trim.png" -resize 80x105 -background none \
  -gravity center -extent 80x105 "$TMP/logo-white-80x105.png"
magick "$TMP/logo-trim.png" -resize 80x100 -background none \
  -gravity center -extent 80x100 "$TMP/logo-white-80x100.png"

# Square SVG wrapper around the badge PNG.
python3 - "$TMP/badge-256.png" "$TMP/logo.svg" <<'PY'
import base64, sys
png, out = sys.argv[1], sys.argv[2]
data = base64.b64encode(open(png, 'rb').read()).decode()
svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" '
       'viewBox="0 0 256 256">'
       f'<image width="256" height="256" href="data:image/png;base64,{data}"/>'
       '</svg>\n')
open(out, 'w').write(svg)
PY

# Horizontal lockups used by desktop-base (logo + gsbtzos text).
magick -size 581x256 xc:none -fill '#0b1b2b' \
  -draw 'roundrectangle 4,4 576,251 28,28' \
  \( "$TMP/badge-256.png" -resize 180x180 \) \
  -gravity northwest -geometry +20+38 -composite \
  -font DejaVu-Sans-Bold -pointsize 76 -fill white \
  -gravity northwest -annotate +215+160 'gsbtzos' \
  "$TMP/lockup-text-581x256.png"
magick -size 759x256 xc:none -fill '#0b1b2b' \
  -draw 'roundrectangle 4,4 754,251 28,28' \
  \( "$TMP/badge-256.png" -resize 180x180 \) \
  -gravity northwest -geometry +20+38 -composite \
  -font DejaVu-Sans-Bold -pointsize 76 -fill white \
  -gravity northwest -annotate +215+160 'gsbtzos 1.0' \
  "$TMP/lockup-version-759x256.png"

for spec in "text 581 256 291 146" "version 759 256 380 190"; do
  set -- $spec
  name=$1; w=$2; h=$3; w128=$4; w64=$5
  cp "$TMP/lockup-${name}-${w}x${h}.png" "$TMP/lockup-${name}-256.png"
  magick "$TMP/lockup-${name}-${w}x${h}.png" -resize "${w128}x128" \
    "$TMP/lockup-${name}-128.png"
  magick "$TMP/lockup-${name}-${w}x${h}.png" -resize "${w64}x64" \
    "$TMP/lockup-${name}-64.png"
done

python3 - "$TMP/lockup-text-581x256.png" "$TMP/logo-text.svg" <<'PY'
import base64, sys
png, out = sys.argv[1], sys.argv[2]
data = base64.b64encode(open(png, 'rb').read()).decode()
svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="581" height="256" '
       'viewBox="0 0 581 256">'
       f'<image width="581" height="256" href="data:image/png;base64,{data}"/>'
       '</svg>\n')
open(out, 'w').write(svg)
PY
python3 - "$TMP/lockup-version-759x256.png" "$TMP/logo-text-version.svg" <<'PY'
import base64, sys
png, out = sys.argv[1], sys.argv[2]
data = base64.b64encode(open(png, 'rb').read()).decode()
svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="759" height="256" '
       'viewBox="0 0 759 256">'
       f'<image width="759" height="256" href="data:image/png;base64,{data}"/>'
       '</svg>\n')
open(out, 'w').write(svg)
PY

# Install the logo set into the system locations.
install -d "$INC/usr/share/pixmaps" \
           "$INC/usr/share/icons/hicolor/256x256/apps" \
           "$INC/usr/share/icons/hicolor/48x48/apps" \
           "$INC/usr/share/icons/hicolor/scalable/apps" \
           "$INC/usr/share/desktop-base/debian-logos" \
           "$INC/usr/share/plymouth/themes/joy" \
           "$INC/var/lib/swcatalog/icons/debian-trixie-main/48x48" \
           "$INC/var/lib/swcatalog/icons/debian-trixie-main/64x64" \
           "$INC/var/lib/swcatalog/icons/debian-trixie-main/128x128"

cp "$TMP/badge-256.png" "$INC/usr/share/pixmaps/gsbtzos-logo.png"
cp "$TMP/badge-48.png"  "$INC/usr/share/pixmaps/debian-logo.png"
cp "$TMP/badge-256.png" "$INC/usr/share/icons/hicolor/256x256/apps/gsbtzos-logo.png"
cp "$TMP/badge-48.png"  "$INC/usr/share/icons/hicolor/48x48/apps/gsbtzos-logo.png"
cp "$TMP/logo.svg"      "$INC/usr/share/icons/hicolor/scalable/apps/gsbtzos-logo.svg"

cp "$TMP/badge-64.png"  "$INC/usr/share/desktop-base/debian-logos/logo-64.png"
cp "$TMP/badge-128.png" "$INC/usr/share/desktop-base/debian-logos/logo-128.png"
cp "$TMP/badge-256.png" "$INC/usr/share/desktop-base/debian-logos/logo-256.png"
cp "$TMP/logo.svg"      "$INC/usr/share/desktop-base/debian-logos/logo.svg"
cp "$TMP/lockup-text-64.png"    "$INC/usr/share/desktop-base/debian-logos/logo-text-64.png"
cp "$TMP/lockup-text-128.png"   "$INC/usr/share/desktop-base/debian-logos/logo-text-128.png"
cp "$TMP/lockup-text-256.png"   "$INC/usr/share/desktop-base/debian-logos/logo-text-256.png"
cp "$TMP/logo-text.svg"         "$INC/usr/share/desktop-base/debian-logos/logo-text.svg"
cp "$TMP/lockup-version-64.png"  "$INC/usr/share/desktop-base/debian-logos/logo-text-version-64.png"
cp "$TMP/lockup-version-128.png" "$INC/usr/share/desktop-base/debian-logos/logo-text-version-128.png"
cp "$TMP/lockup-version-256.png" "$INC/usr/share/desktop-base/debian-logos/logo-text-version-256.png"
cp "$TMP/logo-text-version.svg"  "$INC/usr/share/desktop-base/debian-logos/logo-text-version.svg"

cp "$TMP/logo-white-121x150.png" "$INC/usr/share/plymouth/debian-logo.png"
cp "$TMP/logo-white-80x105.png"  "$INC/usr/share/plymouth/themes/joy/debian_logo.png"
cp "$TMP/logo-white-80x100.png"  "$INC/usr/share/plymouth/themes/joy/debian_logo16.png"

for s in 48 64 128; do
  cp "$TMP/badge-${s}.png" "$INC/var/lib/swcatalog/icons/debian-trixie-main/${s}x${s}/debian-logo.png"
  cp "$TMP/badge-${s}.png" "$INC/var/lib/swcatalog/icons/debian-trixie-main/${s}x${s}/reportbug-gtk_debian-swirl.png"
done

# Plymouth theme name/description.
cp "$CHROOT/usr/share/plymouth/themes/joy/joy.plymouth" \
   "$INC/usr/share/plymouth/themes/joy/joy.plymouth"
sed -i -e 's/^Name=.*/Name=gsbtzos 1.0/' \
       -e 's/^Description=.*/Description=gsbtzos 1.0 boot splash/' \
       "$INC/usr/share/plymouth/themes/joy/joy.plymouth"

# ---------------------------------------------------------------------------
# 4. Calamares branding images
# ---------------------------------------------------------------------------
log "Building Calamares branding images"
BRAND="$INC/etc/calamares/branding/gsbtzos"
rm -f "$BRAND/debian-logo.png"
cp "$TMP/badge-256.png"      "$BRAND/gsbtzos-logo.png"
cp "$TMP/logo-white-256.png" "$BRAND/gsbtzos-logo-white.png"

# Welcome image: dark gradient + badge + wordmark.
magick -size 457x300 gradient:'#0b1b2b-#123a5a' \
  \( "$TMP/badge-256.png" -resize 160x160 \) \
  -gravity northwest -geometry +28+70 -composite \
  -font DejaVu-Sans-Bold -pointsize 36 -fill white \
  -gravity northwest -annotate +205+125 'gsbtzos' \
  -font DejaVu-Sans -pointsize 22 -fill '#9fc7e8' \
  -gravity northwest -annotate +207+172 '1.0' \
  "$BRAND/welcome.png"

# Slideshow image: wallpaper crop with dark overlay and the badge.
magick "$HOST_HOME/Desktop/Temp/Обои.png" \
  -resize 800x480^ -gravity center -extent 800x480 \
  -fill black -colorize 55 \
  \( "$TMP/badge-256.png" -resize 220x220 \) \
  -gravity center -composite \
  "$BRAND/slide1.png"

# Update branding.desc images/URLs.
sed -i -e 's|productLogo:         "debian-logo.png"|productLogo:         "gsbtzos-logo-white.png"|' \
       -e 's|productIcon:         "debian-logo.png"|productIcon:         "gsbtzos-logo.png"|' \
       -e 's|productUrl:          https://example.com/|productUrl:          https://gsbtz.site/|' \
       -e 's|supportUrl:          https://example.com/|supportUrl:          https://gsbtz.site/|' \
       -e 's|knownIssuesUrl:      https://example.com/|knownIssuesUrl:      https://gsbtz.site/|' \
       -e 's|releaseNotesUrl:     https://example.com/|releaseNotesUrl:     https://gsbtz.site/|' \
       -e 's|donateUrl:           https://example.com/|donateUrl:           https://gsbtz.site/|' \
       "$BRAND/branding.desc"

# Replace the Calamares slideshow with a prominent bilingual warning.
cat > "$BRAND/show.qml" <<'EOF'
/* gsbtzos 1.0 Calamares slideshow warning.
 * Based on Debian's show.qml (GPL-2.0-or-later).
 */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    Timer {
        interval: 20000
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Image {
            id: background1
            source: "slide1.png"
            width: 467; height: 280
            fillMode: Image.PreserveAspectFit
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Rectangle {
            width: 467; height: 280
            anchors.centerIn: background1
            color: "#dd550000"
            radius: 10
            Text {
                anchors.fill: parent
                anchors.margins: 14
                text: "НЕ УСТАНАВЛИВАЙТЕ ЭТО ГОВНО —\nОНО СЛОМАЕТ ВАМ КОМПУТЕР.\n\nDO NOT INSTALL THIS SHIT —\nIT WILL BREAK YOUR COMPUTER.\n\nНо если хотите — выберите хотя бы, куда ставить.\nIf you still want to — at least choose where to put it."
                color: "#ffffff"
                font.pixelSize: 16
                font.bold: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
EOF

# ---------------------------------------------------------------------------
# 5. Look-and-feel layout, splash and Plasma defaults
# ---------------------------------------------------------------------------
log "Patching GSBTZ_OS1 layout and adding splash"
LAYOUT="$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1/contents/layouts/org.kde.plasma.desktop-layout.js"
python3 - "$LAYOUT" <<'PY'
import json, sys
p = sys.argv[1]
s = open(p).read()
start = s.index('var layout = ') + len('var layout = ')
end = s.index('\n;', start)
d = json.loads(s[start:end])

WALL = '/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png'

def repl(o):
    if isinstance(o, dict):
        return {k: repl(v) for k, v in o.items()}
    if isinstance(o, list):
        return [repl(v) for v in o]
    if isinstance(o, str):
        o = o.replace('/home/fnafmare/.local/share/plasma/plasmoids/',
                      '/usr/share/plasma/plasmoids/')
        o = o.replace('/run/media/fnafmare/Ventoy/Без имени.png', WALL)
        o = o.replace('/home/fnafmare/Pictures/Nier/', WALL.rsplit('/', 1)[0] + '/')
        o = o.replace('/home/fnafmare/Pictures/Nier/Yorha NieR Automata Live Wallpaper.mp4', WALL)
        return o
    return o

d = repl(d)
desk = d['desktops'][0]
desk['config']['/']['wallpaperplugin'] = 'org.kde.image'
desk['config']['/Wallpaper/org.kde.image/General']['Image'] = WALL
desk['config'].pop('/Wallpaper/kaloca.dynamic.video.wallpaper/General', None)
desk['config']['/Wallpaper/org.kde.slideshow/General'] = {
    'Image': 'file://' + WALL,
    'SlidePaths': '/usr/share/wallpapers/GSBTZ/contents/images/',
}

for panel in d.get('panels', []):
    for applet in panel.get('applets', []):
        plugin = applet.get('plugin')
        cfg = applet.setdefault('config', {})
        if plugin == 'org.kde.plasma.kickoff':
            cfg.setdefault('/General', {})['icon'] = 'gsbtzos-logo'
        elif plugin == 'org.kde.plasma.digitalclock':
            # Plasma 6 stores digital-clock settings in the Appearance group.
            a = cfg.setdefault('/Appearance', {})
            a.pop('enabledCalendarPlugins', None)
            a.pop('fixedFont', None)
            a.pop('customSpacing', None)
            a['fontFamily'] = 'DejaVu Sans'
            a['fontStyleName'] = 'Bold'
            a['fontSize'] = '6'
            a['fontWeight'] = '700'
            cfg.pop('/General', None)
        elif plugin == 'org.kde.plasma.icontasks':
            cfg.setdefault('/General', {})['launchers'] = (
                'applications:org.kde.plasma-systemmonitor.desktop,'
                'applications:systemsettings.desktop,'
                'applications:org.kde.dolphin.desktop,'
                'applications:legsbreaker.desktop'
            )
        elif plugin == 'luisbocanegra.panel.colorizer':
            grp = cfg.get('/General')
            if grp is None or 'panelWidgets' not in grp:
                grp = cfg.setdefault('/', {})
            raw = grp.get('panelWidgets')
            if raw:
                try:
                    widgets = json.loads(raw)
                except ValueError:
                    widgets = None
                if widgets is not None:
                    cleaned = []
                    for w in widgets:
                        name = w.get('name', '')
                        if not name or name == 'nekobox':
                            continue
                        if name == 'org.kde.plasma.kickoff':
                            w['icon'] = 'gsbtzos-logo'
                        cleaned.append(w)
                    grp['panelWidgets'] = json.dumps(
                        cleaned, ensure_ascii=False, separators=(',', ':'))

out = ('var plasma = getApiVersion(1);\n\nvar layout = '
       + json.dumps(d, ensure_ascii=False, indent=4)
       + ';\n\nplasma.loadSerializedLayout(layout);\n')
open(p, 'w').write(out)
PY

# Splash screen based on the Breeze splash, with our wallpaper/logo.
SPLASH="$INC/usr/share/plasma/look-and-feel/GSBTZ_OS1/contents/splash"
install -d "$SPLASH/images"
cp "$CHROOT/usr/share/plasma/look-and-feel/org.kde.breeze.desktop/contents/splash/images/busywidget.svgz" \
   "$SPLASH/images/busywidget.svgz"
cp "$TMP/badge-256.png" "$SPLASH/images/gsbtzos-logo.png"
cat > "$SPLASH/Splash.qml" <<'EOF'
/*
    gsbtzos 1.0 splash screen
    Based on the Breeze splash screen (GPL-2.0-or-later).
*/
import QtQuick
import org.kde.kirigami 2 as Kirigami

Rectangle {
    id: root
    color: "#0b1b2b"

    property int stage

    onStageChanged: {
        if (stage == 2) {
            introAnimation.running = true;
        } else if (stage == 5) {
            introAnimation.target = busyIndicator;
            introAnimation.from = 1;
            introAnimation.to = 0;
            introAnimation.running = true;
        }
    }

    Image {
        anchors.fill: parent
        source: "file:///usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        opacity: 0.35
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#0b1b2b"
        opacity: 0.55
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            id: logo
            readonly property real size: Kirigami.Units.gridUnit * 10
            anchors.centerIn: parent
            asynchronous: true
            source: "images/gsbtzos-logo.png"
            sourceSize.width: size
            sourceSize.height: size
        }

        Image {
            id: busyIndicator
            y: parent.height - (parent.height - logo.y) / 2 - height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            asynchronous: true
            source: "images/busywidget.svgz"
            sourceSize.height: Kirigami.Units.gridUnit * 2
            sourceSize.width: Kirigami.Units.gridUnit * 2
            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 2000
                loops: Animation.Infinite
                running: Kirigami.Units.longDuration > 1
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Kirigami.Units.gridUnit * 2
            color: "#ffffff"
            text: "gsbtzos 1.0"
            font.pointSize: 12
            font.bold: true
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: Kirigami.Units.veryLongDuration * 2
        easing.type: Easing.InOutQuad
    }
}
EOF

# ---------------------------------------------------------------------------
# 6. System-wide KDE defaults
# ---------------------------------------------------------------------------
log "Writing system-wide KDE defaults"
install -d "$INC/etc/xdg" "$INC/etc/sddm.conf.d" "$INC/etc/plymouth" \
           "$INC/etc/skel/Desktop"

cat > "$INC/etc/xdg/kdeglobals" <<'EOF'
[General]
BrowserApplication=legsbreaker.desktop
ColorScheme=GSBTZ_OS11

[Icons]
Theme=Memphis98

[KDE]
LookAndFeelPackage=GSBTZ_OS1
SingleClick=false
widgetStyle=Windows
EOF

cat > "$INC/etc/xdg/kcminputrc" <<'EOF'
[Mouse]
cursorTheme=ModernXP2
EOF

cat > "$INC/etc/xdg/kwinrc" <<'EOF'
[org.kde.kdecoration2]
BorderSize=Normal
NoPlugin=false
library=org.kde.kwin.aurorae.v2
theme=__aurorae__svg__windows-classic-hidpi

[TabBox]
LayoutName=org.kde.breeze.desktop
EOF

cat > "$INC/etc/xdg/plasmarc" <<'EOF'
[Theme]
name=memphis-semitranslucent
EOF

cat > "$INC/etc/xdg/ksplashrc" <<'EOF'
[KSplash]
Engine=KSplashQML
Theme=GSBTZ_OS1
EOF

cat > "$INC/etc/xdg/kscreenlockerrc" <<'EOF'
[Greeter]
WallpaperPlugin=org.kde.image

[Greeter][Wallpaper][org.kde.image][General]
Image=/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png
EOF

cat > "$INC/etc/xdg/kcm-about-distrorc" <<'EOF'
[General]
LogoPath=gsbtzos-logo
Version=1.0
EOF

# New users get the same KDE defaults and a ready-to-use hyfetch config.
install -d "$INC/etc/skel/.config"
for f in kdeglobals ksplashrc kcminputrc kwinrc plasmarc kscreenlockerrc kcm-about-distrorc; do
  cp "$INC/etc/xdg/$f" "$INC/etc/skel/.config/$f"
done
cat > "$INC/etc/skel/.config/hyfetch.json" <<'EOF'
{
    "preset": "rainbow",
    "mode": "rgb",
    "light_dark": "dark",
    "lightness": null,
    "color_align": {
        "mode": "horizontal",
        "custom_colors": {},
        "fore_back": []
    },
    "backend": "neofetch",
    "args": "--stdout=off",
    "distro": null,
    "pride_month_shown": [],
    "pride_month_disable": false
}
EOF

cat > "$INC/etc/sddm.conf.d/10-gsbtzos.conf" <<'EOF'
[Theme]
Current=gsbtzos
EOF

cat > "$INC/etc/plymouth/plymouthd.conf" <<'EOF'
[Daemon]
Theme=joy
EOF

# ---------------------------------------------------------------------------
# 7. SDDM theme
# ---------------------------------------------------------------------------
log "Creating gsbtzos SDDM theme"
rm -rf "$INC/usr/share/sddm/themes/gsbtzos"
install -d "$INC/usr/share/sddm/themes"
cp -a "$CHROOT/usr/share/sddm/themes/breeze" "$INC/usr/share/sddm/themes/gsbtzos"
cp "$TMP/badge-256.png" "$INC/usr/share/sddm/themes/gsbtzos/logo.png"
magick "$INC/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png" \
  -resize 1920x1080^ -gravity center -extent 1920x1080 \
  -fill black -colorize 45 \
  "$INC/usr/share/sddm/themes/gsbtzos/background.png"
magick "$INC/usr/share/wallpapers/GSBTZ/contents/images/gsbtzos-wallpaper.png" \
  -resize 400x225^ -gravity center -extent 400x225 \
  "$INC/usr/share/sddm/themes/gsbtzos/preview.png"
cat > "$INC/usr/share/sddm/themes/gsbtzos/theme.conf" <<'EOF'
[General]
showlogo=shown
showClock=true
logo=/usr/share/sddm/themes/gsbtzos/logo.png
type=image
color=#000080
fontSize=10
background=/usr/share/sddm/themes/gsbtzos/background.png
needsFullUserModel=false
EOF
if [ -f "$INC/usr/share/sddm/themes/gsbtzos/metadata.desktop" ]; then
  python3 - "$INC/usr/share/sddm/themes/gsbtzos/metadata.desktop" <<'PY'
import sys
p = sys.argv[1]
out = []
for line in open(p).read().splitlines():
    if line.startswith(('Name[', 'Description[')):
        continue
    if line.startswith('Name='):
        line = 'Name=gsbtzos'
    elif line.startswith('Description='):
        line = 'Description=gsbtzos 1.0 login screen'
    out.append(line)
open(p, 'w').write('\n'.join(out) + '\n')
PY
fi

# ---------------------------------------------------------------------------
# 8. Default browser (LegsBreaker)
# ---------------------------------------------------------------------------
log "Configuring LegsBreaker as the default browser"
rm -rf "$INC/etc/firefox-esr"
cat > "$INC/etc/xdg/mimeapps.list" <<'EOF'
[Default Applications]
text/html=legsbreaker.desktop
application/xhtml+xml=legsbreaker.desktop
application/xml=legsbreaker.desktop
text/xml=legsbreaker.desktop
application/rss+xml=legsbreaker.desktop
application/rdf+xml=legsbreaker.desktop
x-scheme-handler/http=legsbreaker.desktop
x-scheme-handler/https=legsbreaker.desktop
x-scheme-handler/ftp=legsbreaker.desktop

[Added Associations]
text/html=legsbreaker.desktop;
application/xhtml+xml=legsbreaker.desktop;
application/xml=legsbreaker.desktop;
text/xml=legsbreaker.desktop;
application/rss+xml=legsbreaker.desktop;
application/rdf+xml=legsbreaker.desktop;
x-scheme-handler/http=legsbreaker.desktop;
x-scheme-handler/https=legsbreaker.desktop;
x-scheme-handler/ftp=legsbreaker.desktop;
EOF

# ---------------------------------------------------------------------------
# 9. Pictures, Music, desktop shortcut
# ---------------------------------------------------------------------------
log "Copying Pictures and Music into /etc/skel"
install -d "$INC/etc/skel/Pictures" "$INC/etc/skel/Music"
cp -a "$HOST_HOME/Desktop/Temp/Эти картинки добавить в папку Pictures/." \
      "$INC/etc/skel/Pictures/"
cp -a "$HOST_HOME/Desktop/Temp/Это закинуть в Music/." \
      "$INC/etc/skel/Music/"

cat > "$INC/etc/skel/Desktop/gsbtz.site.desktop" <<'EOF'
[Desktop Entry]
Type=Link
Name=gsbtz.site
URL=https://gsbtz.site
Icon=legsbreaker
EOF
chmod 755 "$INC/etc/skel/Desktop/gsbtz.site.desktop"

# Use the gsbtzos badge as the default user avatar (replaces the Debian swirl).
cp "$TMP/badge-256.png" "$INC/etc/skel/.face"

# ---------------------------------------------------------------------------
# 10. Hooks: remove default themes, fix ownership, branding
# ---------------------------------------------------------------------------
log "Updating live-build hooks"
cat > "$ROOT/gsbtzos-iso/config/hooks/live/0800-remove-default-themes.hook.chroot" <<'EOF'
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

# Remove the unused Debian Calamares branding.
rm -rf /etc/calamares/branding/debian

# Remove Debian-branded Plymouth themes; keep joy (rebranded), text, details.
for d in debian-theme spacefun ceratopsian emerald futureprototype homeworld \
         lines moonlight softwaves tribar; do
  rm -rf "/usr/share/plymouth/themes/$d"
done

# Drop the legacy BreezeClassic colour scheme.
rm -f /usr/share/color-schemes/BreezeClassic.colors
EOF
chmod 755 "$ROOT/gsbtzos-iso/config/hooks/live/0800-remove-default-themes.hook.chroot"

cat > "$ROOT/gsbtzos-iso/config/hooks/live/0900-fix-ownership.hook.chroot" <<'EOF'
#!/bin/bash
chown -R root:root /etc/skel /etc/calamares /etc/xdg \
  /etc/sddm.conf.d /etc/plymouth /var/lib/swcatalog \
  /etc/apt/preferences.d /usr/local/bin /usr/lib/legsbreaker \
  /usr/share/applications /usr/share/doc/legsbreaker 2>/dev/null || true
for d in icons wallpapers sounds color-schemes plasma aurorae sddm calamares \
         pixmaps plymouth desktop-base; do
  if [ -d "/usr/share/$d" ]; then
    chown -R root:root "/usr/share/$d" || true
  fi
done
EOF
chmod 755 "$ROOT/gsbtzos-iso/config/hooks/live/0900-fix-ownership.hook.chroot"

log "Theme application complete"
