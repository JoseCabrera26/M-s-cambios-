# ═══════════════════════════════════════════════════════════════
# PROGUARD RULES - Tasas de Cambio Venezuela
# ═══════════════════════════════════════════════════════════════

# ─────────────────────────────────────────────────────────────────
# GOOGLE PLAY CORE (CRÍTICO - Soluciona el error de R8)
# ─────────────────────────────────────────────────────────────────
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Split Install (Deferred Components)
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**

# ─────────────────────────────────────────────────────────────────
# FLUTTER
# ─────────────────────────────────────────────────────────────────
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Flutter Deferred Components
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }
-dontwarn io.flutter.embedding.engine.deferredcomponents.**

# ─────────────────────────────────────────────────────────────────
# DIO - HTTP Client
# ─────────────────────────────────────────────────────────────────
-keep class dio.** { *; }
-dontwarn dio.**

# OkHttp (usado por Dio)
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**

# ─────────────────────────────────────────────────────────────────
# GSON / JSON
# ─────────────────────────────────────────────────────────────────
-keepattributes Signature
-keepattributes *Annotation*
-dontwarn sun.misc.**
-keep class com.google.gson.** { *; }

# ─────────────────────────────────────────────────────────────────
# SQFLITE
# ─────────────────────────────────────────────────────────────────
-keep class com.tekartik.sqflite.** { *; }

# ─────────────────────────────────────────────────────────────────
# SHARED PREFERENCES
# ─────────────────────────────────────────────────────────────────
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# ─────────────────────────────────────────────────────────────────
# CONNECTIVITY PLUS
# ─────────────────────────────────────────────────────────────────
-keep class dev.fluttercommunity.plus.connectivity.** { *; }

# ─────────────────────────────────────────────────────────────────
# GENERAL
# ─────────────────────────────────────────────────────────────────
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Ignorar warnings de librerías
-dontwarn retrofit2.**
-dontwarn org.codehaus.mojo.**
-dontwarn java.nio.file.*
-dontwarn javax.annotation.**