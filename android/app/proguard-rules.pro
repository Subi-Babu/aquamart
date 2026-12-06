# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep http / JSON parsing
-keepattributes Signature
-keepattributes *Annotation*

# Suppress warnings for unused platform classes
-dontwarn com.google.**
-dontwarn io.flutter.**
