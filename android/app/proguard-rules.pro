# AdMob / WorkManager / Room R8クラッシュ対策
-keep class * extends androidx.room.RoomDatabase { *; }
-keep @androidx.room.Entity class * { *; }
-keep class androidx.work.** { *; }
