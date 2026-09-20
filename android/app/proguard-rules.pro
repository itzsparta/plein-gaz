# Règles ProGuard/R8 — projet Flutter.
# Le plugin Flutter fournit déjà l'essentiel ; on ajoute des keeps défensifs
# pour les bibliothèques qui font de la réflexion ou que R8 ne voit pas.

# --- Flutter ---
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# --- Play Core (deferred components / split install référencés par Flutter) ---
# Évite "Missing classes" si Play Core n'est pas dans les deps.
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# --- Firebase (Auth / Firestore via firebase_auth, cloud_firestore) ---
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# --- Modèles sérialisés via réflexion (au cas où) ---
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes EnclosingMethod
-keepattributes InnerClasses
