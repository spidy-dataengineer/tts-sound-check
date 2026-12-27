set -e
cd "$(dirname "$0")"; BT=$(ls -d $ANDROID_HOME/build-tools/3[45]* | sort -V | tail -1); J=$ANDROID_HOME/platforms/android-34/android.jar; [ -f $J ] || J=$(ls $ANDROID_HOME/platforms/*/android.jar | sort -V | tail -1)
mkdir -p o c; javac -source 11 -target 11 -cp $J -d c src/Run.java; $BT/d8 --lib $J --min-api 26 --output o $(find c -name '*.class')
$BT/aapt2 link -I $J --manifest AndroidManifest.xml -A assets -o o/u.apk; (cd o && zip -q u.apk classes.dex); $BT/zipalign -f 4 o/u.apk o/a.apk
keytool -genkeypair -keystore o/k -storepass android -keypass android -alias a -keyalg RSA -validity 30 -dname CN=qa 2>/dev/null
$BT/apksigner sign --ks o/k --ks-pass pass:android o/a.apk
