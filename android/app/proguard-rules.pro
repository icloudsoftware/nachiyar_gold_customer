# === Razorpay SDK ===
-keep class com.razorpay.** { *; }
-keep interface com.razorpay.** { *; }

# === Prevent R8 from removing or complaining about Proguard Annotations used in Razorpay ===
-dontwarn proguard.annotation.Keep
-dontwarn proguard.annotation.KeepClassMembers
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }

# === General safe rules ===
-keepattributes *Annotation*
-keep class **.R$* { *; }

# GPay missing internal classes (ignore warnings, don't fail)
-dontwarn com.google.android.apps.nbu.paisa.inapp.**
-keep class com.google.android.apps.nbu.paisa.inapp.client.api.** { *; }