# R8 rules for the ACUC Jobs release build.
# R8 shrinks and obfuscates the release, and writes a mapping file
# (app/build/outputs/mapping/release/mapping.txt). The Android release workflow
# uploads that file with the bundle, so crash reports in Play Console show real
# class names and line numbers.

# Keep line numbers in crash reports, but hide the source file names.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Capacitor finds plugins and their methods by name at runtime (reflection),
# so every plugin class and its @PluginMethod / @PermissionCallback /
# @ActivityCallback methods must keep their names.
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod,Exceptions
-keep class com.getcapacitor.** { *; }
-keep @com.getcapacitor.annotation.CapacitorPlugin class * { *; }
-keep @com.getcapacitor.NativePlugin class * { *; }
-keep public class * extends com.getcapacitor.Plugin { *; }
-keepclassmembers class * {
    @com.getcapacitor.PluginMethod public <methods>;
    @com.getcapacitor.annotation.PermissionCallback <methods>;
    @com.getcapacitor.annotation.ActivityCallback <methods>;
}

# Methods the web page calls through a JavaScript bridge.
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# The app's own native code (MainActivity, FastStart, PageLoader, the
# biometric and secure-storage plugins) and the Cordova compatibility layer.
-keep class jobs.acuc.app.** { *; }
-keep class org.apache.cordova.** { *; }

# Capacitor plugins from npm (official, Firebase, community file opener).
-keep class com.capacitorjs.plugins.** { *; }
-keep class io.capawesome.** { *; }
-keep class com.capacitorjs.community.** { *; }
-keep class com.ahm.capacitor.** { *; }

# Firebase / Google sign-in models read by reflection.
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**
-dontwarn org.apache.cordova.**

# Encrypted key store (androidx.security-crypto uses Google Tink). Tink refers
# to compile-time-only annotations that are not shipped with the app, and it
# reads its protobuf key classes by reflection, so keep it whole.
-keep class com.google.crypto.tink.** { *; }
-keep class * extends com.google.protobuf.GeneratedMessageLite { *; }
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn com.google.j2objc.annotations.**
-dontwarn org.checkerframework.**

# The Firebase sign-in plugin has optional Facebook / Twitter / Play Games handlers. ACUC uses
# Google and Apple only, so those SDKs are not in the app; don't fail the build over them.
-dontwarn com.facebook.**
-dontwarn com.twitter.sdk.**
-dontwarn com.google.android.gms.games.**
