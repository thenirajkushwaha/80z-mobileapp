###############################################################
#                      PHONEPE SDK RULES                      #
###############################################################

# Keep all PhonePe SDK classes
-keep class com.phonepe.** { *; }
-dontwarn com.phonepe.**

# Needed for Kotlin metadata (PhonePe uses Kotlin)
-keep class kotlin.Metadata { *; }

# Prevent Flutter / Dart classes from being removed
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Prevent JSON fields from being stripped (PhonePe uses GSON)
-keepclassmembers class * {
    @com.google.gson.annotations.SerializedName <fields>;
}

# OkHttp / Retrofit - used internally by PhonePe
-dontwarn okhttp3.**
-dontwarn okio.**
-dontwarn retrofit2.**
-keep class okhttp3.** { *; }
-keep class okio.** { *; }
-keep class retrofit2.** { *; }

# Keep your own package classes
-keep class com.neumind.eightyz.** { *; }

# Keep annotation + signature info
-keepattributes *Annotation*
-keepattributes Signature


###############################################################
#                       RAZORPAY RULES                        #
###############################################################

# Razorpay classes
-keep class com.razorpay.** { *; }


###############################################################
#                         GOOGLE PAY                          #
###############################################################

# Ignore warnings for Google Pay SDK classes
-dontwarn com.google.android.apps.nbu.paisa.inapp.client.api.PaymentsClient
-dontwarn com.google.android.apps.nbu.paisa.inapp.client.api.Wallet
-dontwarn com.google.android.apps.nbu.paisa.inapp.client.api.WalletUtils


###############################################################
#                    MISC REQUIRED RULES                      #
###############################################################

# Ignore missing ProGuard annotation classes
-dontwarn proguard.annotation.Keep
-dontwarn proguard.annotation.KeepClassMembers