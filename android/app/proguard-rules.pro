# Google ML Kit text recognition — only Latin script is used in this app
# (see TextRecognitionService), but the plugin references optional
# script-specific classes (Chinese/Japanese/Korean/Devanagari) that aren't
# bundled unless you add those specific ML Kit dependencies. R8 can't
# resolve them at build time even though they're never actually called at
# runtime, so these keep rules tell it to leave them alone instead of
# failing the build.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-dontwarn com.google.mlkit.vision.text.devanagari.**

-keep class com.google.mlkit.vision.text.** { *; }