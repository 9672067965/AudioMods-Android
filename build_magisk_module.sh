#!/bin/bash

set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
BUILD="$ROOT/build/AudioMods-Android"
DIST="$ROOT/dist"

rm -rf "$BUILD"
mkdir -p "$BUILD" "$DIST"

cp -a "$ROOT/Patch/system" "$BUILD/"
mkdir -p "$BUILD/system/vendor"
cp -a "$ROOT/Patch/vendor/." "$BUILD/system/vendor/"

mkdir -p \
  "$BUILD/system/priv-app/Ds" \
  "$BUILD/system/priv-app/DsUI" \
  "$BUILD/system/priv-app/XiaomiParts" \
  "$BUILD/system/priv-app/JamesDSP" \
  "$BUILD/system/priv-app/LesserAudioSwitch"

cp "$ROOT/Patch/apks/Ds.apk" "$BUILD/system/priv-app/Ds/Ds.apk"
cp "$ROOT/Patch/apks/DsUI.apk" "$BUILD/system/priv-app/DsUI/DsUI.apk"
cp "$ROOT/Patch/system/priv-app/XiaomiParts/XiaomiParts.apk" \
  "$BUILD/system/priv-app/XiaomiParts/XiaomiParts.apk"
cp "$ROOT/Modules/JamesDSP/JamesDSP-v1.6.14-51-root-full-universal-release-signed.apk" \
  "$BUILD/system/priv-app/JamesDSP/JamesDSP.apk"
cp "$ROOT/Patch/apks/com.nordskog.LesserAudioSwitch_2.8.4-133_minAPI14_maxAPI29(nodpi)_apkmirror.com.apk" \
  "$BUILD/system/priv-app/LesserAudioSwitch/LesserAudioSwitch.apk"

cat > "$BUILD/module.prop" <<'EOF'
id=audiomods_android
name=AudioMods Android
version=v1.0
versionCode=1
author=9672067965
description=Combined Dirac, Dolby Digital Plus, JamesDSP, and XiaomiParts audio module
EOF

cat > "$BUILD/system.prop" <<'EOF'
persist.audio.dirac.speaker=true
sys.keep_app_1=com.dolby.ds1appUI
sys.keep_app_2=com.dolby
sys.keep_app_3=com.xiaomi.parts
EOF

cat > "$BUILD/system/vendor.prop" <<'EOF'
persist.audio.dirac.speaker=true
EOF

cat > "$BUILD/service.sh" <<'EOF'
#!/system/bin/sh

settings put global hidden_api_policy 1
EOF

chmod 755 "$BUILD/service.sh"

cat > "$BUILD/customize.sh" <<'EOF'
REPLACE="
/system/etc/audio_effects.conf
/system/vendor/etc/audio_effects.xml
/vendor/etc/audio_effects.xml
/vendor/etc/audio_policy_configuration.xml
/vendor/etc/audio_policy_volumes.xml
/vendor/etc/default_volume_tables.xml
"
EOF

mkdir -p "$BUILD/META-INF/com/google/android"

cat > "$BUILD/META-INF/com/google/android/update-binary" <<'EOF'
#!/sbin/sh

umask 022

OUTFD=$2
ZIPFILE=$3

mount /data 2>/dev/null

if [ -f /data/adb/magisk/util_functions.sh ]; then
  . /data/adb/magisk/util_functions.sh
else
  echo " ! Unable to locate Magisk utilities"
  exit 1
fi

setup_flashable
unzip -o "$ZIPFILE" module.prop customize.sh service.sh system.prop system/vendor.prop -d $TMPDIR >&2
unzip -o "$ZIPFILE" 'system/*' -d $TMPDIR >&2
unzip -o "$ZIPFILE" 'META-INF/*' -d $TMPDIR >&2

install_module
EOF

chmod 755 "$BUILD/META-INF/com/google/android/update-binary"

cat > "$BUILD/META-INF/com/google/android/updater-script" <<'EOF'
#MAGISK
EOF

ZIP="$DIST/AudioMods-Android-Magisk-v1.0.zip"
cd "$BUILD"
rm -f "$ZIP"
zip -qr "$ZIP" .

echo "Built $ZIP"
