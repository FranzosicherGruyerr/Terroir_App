# Ignorer les avertissements liés à Stripe Push Provisioning
-dontwarn com.stripe.android.pushProvisioning.**
-dontwarn com.reactnativestripesdk.**

# Garder les classes nécessaires pour Stripe
-keep class com.stripe.android.** { *; }
