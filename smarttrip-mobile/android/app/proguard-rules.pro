# flutter_local_notifications stores scheduled notifications with Gson; R8 strips the
# generic signatures Gson's TypeToken needs, and the release app crashed on start.
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-keep class com.dexterous.** { *; }

# fl_location (under geofence_service) sends each position to Dart as Gson JSON; once R8
# renamed LocationData's fields, live tracking got no positions and never marked a visit.
-keep class com.pravera.** { *; }
