#!/bin/bash
# Prepares android/build from the installed Godot template and adds the ads plugin.
# Run it once after a clone and again after changing ads.cfg or android_src/.
set -e
cd "$(dirname "$0")/.."
V=4.5.1.stable
Z="${GODOT_TEMPLATES:-$HOME/.local/share/godot/export_templates/$V}/android_source.zip"
TEST_APP="ca-app-pub-3940256099942544~3347511713"   # Google's public sample app
APP=$(sed -n 's/^app_id="\(.*\)"/\1/p' ads.cfg)
rm -rf android/build; mkdir -p android/build
unzip -q "$Z" -d android/build
echo -n "$V" > android/.build_version
touch android/build/.gdignore
mkdir -p android/build/src/com/whsto/ads
cp android_src/WhstoAds.java android/build/src/com/whsto/ads/
python3 - "${APP:-$TEST_APP}" <<'P'
import sys, re
p = 'android/build/AndroidManifest.xml'; t = open(p).read()
t = t.replace('<application', '<application\n        android:enableOnBackInvokedCallback="false"', 1)   # Android 16 would swallow the back button
m = f'''        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="{sys.argv[1]}" />
        <meta-data android:name="org.godotengine.plugin.v2.WhstoAds" android:value="com.whsto.ads.WhstoAds" />
'''
assert t.count('</application>') == 1
open(p, 'w').write(t.replace('</application>', m + '    </application>'))
p = 'android/build/config.gradle'; t = open(p).read()
n = re.sub(r'(compileSdk\s*: )\d+', r'\g<1>36', t); n = re.sub(r'(targetSdk\s*: )\d+', r'\g<1>36', n)
assert n != t
open(p, 'w').write(n)   # Google Play asks for Android 16
p = 'android/build/build.gradle'; t = open(p).read()
n = re.sub(r'(\ndependencies \{\n)', r'''\1    implementation "com.google.android.gms:play-services-ads:24.4.0"
    implementation "com.google.android.ump:user-messaging-platform:3.2.0"
''', t, count=1)
assert n != t
# The extra lint pass only checks Godot's own template and needs dozens of downloads.
open(p, 'w').write(n + '\nandroid { lint { checkReleaseBuilds false } }\n')
P
echo "android/build is ready (app id: ${APP:-Google test})"
