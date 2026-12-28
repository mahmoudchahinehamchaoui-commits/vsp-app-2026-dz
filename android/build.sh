#!/usr/bin/env bash
# Construit VolleyStatsPro.apk : une WebView qui affiche assets/index.html.
# Outils Android installés avec apt : aapt, dalvik-exchange (dx), apksigner,
# android-sdk-build-tools (zipalign) et android-sdk-platform-23.
set -euo pipefail
cd "$(dirname "$0")"

ANDROID_JAR="${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}"
ZIPALIGN="${ZIPALIGN:-/usr/lib/android-sdk/build-tools/29.0.3/zipalign}"
OUT=build
KS=debug.keystore
PASS=android
ALIAS=androiddebugkey

rm -rf "$OUT" && mkdir -p "$OUT/classes"

# 1) Manifeste, icônes et fichiers de l'application
aapt package -f -M AndroidManifest.xml -S res -A assets -I "$ANDROID_JAR" -F "$OUT/app-unsigned.apk"

# 2) Compilation Java
javac -source 8 -target 8 -Xlint:-options -classpath "$ANDROID_JAR" -d "$OUT/classes" $(find src -name '*.java')

# 3) Bytecode Java -> DEX, puis ajout à l'APK
jar cf "$OUT/app-classes.jar" -C "$OUT/classes" .
dalvik-exchange --dex --output="$OUT/classes.dex" "$OUT/app-classes.jar"
(cd "$OUT" && aapt add app-unsigned.apk classes.dex)

# 4) Alignement sur 4 octets : indispensable pour resources.arsc (Android 11 et plus).
#    Il doit être fait AVANT la signature.
"$ZIPALIGN" -f 4 "$OUT/app-unsigned.apk" "$OUT/app-aligned.apk"
"$ZIPALIGN" -c 4 "$OUT/app-aligned.apk"

# 5) Clé de signature créée une fois. Ce n'est pas une clé de publication sur le Play Store.
#    Garder le même fichier permet de mettre à jour l'application sans la désinstaller.
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storepass "$PASS" -keypass "$PASS" -alias "$ALIAS" \
    -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=VolleyStatsPro, O=VolleyStatsPro" >/dev/null
fi

# 6) Signature et vérification
apksigner sign --ks "$KS" --ks-pass "pass:$PASS" --ks-key-alias "$ALIAS" --key-pass "pass:$PASS" \
  --out "$OUT/VolleyStatsPro.apk" "$OUT/app-aligned.apk"
apksigner verify --verbose "$OUT/VolleyStatsPro.apk"
echo "APK prêt : $OUT/VolleyStatsPro.apk"
