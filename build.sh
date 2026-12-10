#!/data/user/0/com.agy/files/usr/bin/bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
ANDROID_JAR="/data/user/0/com.agy/files/usr/share/java/android.jar"
OUT="$DIR/build"
STUBS="$OUT/stubs"
CLASSES="$OUT/classes"

rm -rf "$OUT"
mkdir -p "$STUBS/de/robv/android/xposed/callbacks" "$CLASSES"

cat > "$STUBS/de/robv/android/xposed/IXposedHookLoadPackage.java" << 'EOF'
package de.robv.android.xposed;
import de.robv.android.xposed.callbacks.XC_LoadPackage;
public interface IXposedHookLoadPackage {
    void handleLoadPackage(XC_LoadPackage.LoadPackageParam lpparam) throws Throwable;
}
EOF

cat > "$STUBS/de/robv/android/xposed/callbacks/XC_LoadPackage.java" << 'EOF'
package de.robv.android.xposed.callbacks;
public abstract class XC_LoadPackage {
    public static final class LoadPackageParam {
        public String packageName;
        public ClassLoader classLoader;
    }
}
EOF

cat > "$STUBS/de/robv/android/xposed/XC_MethodHook.java" << 'EOF'
package de.robv.android.xposed;
public abstract class XC_MethodHook {
    public static final class MethodHookParam {
        public Object thisObject;
        public Object[] args;
        public Object getResult() { return null; }
        public void setResult(Object result) {}
    }
    protected void beforeHookedMethod(MethodHookParam param) throws Throwable {}
    protected void afterHookedMethod(MethodHookParam param) throws Throwable {}
}
EOF

cat > "$STUBS/de/robv/android/xposed/XposedBridge.java" << 'EOF'
package de.robv.android.xposed;
public final class XposedBridge {
    public static void log(String text) {}
    public static void log(Throwable t) {}
}
EOF

cat > "$STUBS/de/robv/android/xposed/XposedHelpers.java" << 'EOF'
package de.robv.android.xposed;
public final class XposedHelpers {
    public static Object findAndHookMethod(String className, ClassLoader cl, String methodName, Object... parameterTypesAndCallback) { return null; }
}
EOF

# Compile stubs into separate dir, then compile ModuleMain against stubs + android.jar
mkdir -p "$OUT/stub_classes"
javac -source 11 -target 11 -d "$OUT/stub_classes" $(find "$STUBS" -name "*.java")
javac -source 11 -target 11 -cp "$ANDROID_JAR:$OUT/stub_classes" -d "$CLASSES" "$DIR/src/com/agy/sysuiopt/ModuleMain.java"

# Dex only our ModuleMain classes
d8 --lib "$ANDROID_JAR" --classpath "$OUT/stub_classes" --output "$OUT" $(find "$CLASSES" -name "*.class")

# Package APK with aapt using framework-res.apk
aapt package -f -M "$DIR/AndroidManifest.xml" -S "$DIR/res" -A "$DIR/assets" -I /system/framework/framework-res.apk -F "$OUT/unsigned.apk"
cd "$OUT" && aapt add "$OUT/unsigned.apk" classes.dex

# Align & sign with debug key
zipalign -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
if [ ! -f "$OUT/debug.keystore" ]; then
  keytool -genkeypair -v -keystore "$OUT/debug.keystore" -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=AGY,O=AGY,C=ES" >/dev/null 2>&1
fi
apksigner sign --ks "$OUT/debug.keystore" --ks-pass pass:android --out "$OUT/AGYSysUIOpt.apk" "$OUT/aligned.apk"
ls -lh "$OUT/AGYSysUIOpt.apk"
