# ProGuard kuralları — Flutter release build
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**
-keep class com.sqlveyat.app.** { *; }

# FlutterPlayStoreSplitApplication, deferred components (Play Core) sınıflarına
# referans veriyor; uygulama deferred components kullanmadığı için eksik
# sınıflar R8'de hata değil uyarı olmalı.
-dontwarn com.google.android.play.core.**
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
