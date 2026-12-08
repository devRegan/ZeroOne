-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod,SourceFile,LineNumberTable

-keep class com.zeroone.makerhub.MainActivity { *; }
-keep class com.zeroone.makerhub.ConnectionForegroundService { *; }
-keep class com.zeroone.makerhub.CameraStreamingService { *; }
-keepclasseswithmembers class * {
    native <methods>;
}
