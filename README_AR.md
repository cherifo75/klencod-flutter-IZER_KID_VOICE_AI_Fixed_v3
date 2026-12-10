# IZER KID VOICE AI

تطبيق Flutter لأندرويد يلتقط الصوت من الميكروفون ويعيد تشغيله مباشرة مع رفع النبرة.

## حل خطأ البناء السابق

الخطأ السابق:
`Build failed due to use of deleted Android v1 embedding.`

هذا المشروع يبدأ بملفات Android حديثة ويستخدم:
- `io.flutter.embedding.android.FlutterActivity` (Android Embedding V2)
- `flutterEmbedding = 2`
- Gradle Plugin DSL
- Java 17
- Kotlin Android plugin

## مهم قبل التشغيل

هذا إصدار أولي لتأثير صوت مباشر بسيط. يستخدم سرعة تشغيل AudioTrack لرفع النبرة، لذلك يرفع النبرة ويزيد سرعة الصوت معاً؛ ليس محرك Pitch Shifting احترافياً يحافظ على مدة الكلام أو يغيّر الفورمانت بشكل مستقل. قد تختلف جودة الصوت وزمن التأخير بين الأجهزة.

استخدم سماعات رأس لتقليل رجوع الصوت من مكبر الهاتف إلى الميكروفون. لا يعمل كتغيير صوت داخل المكالمات أو التطبيقات الأخرى.

## طريقة تجهيز Android scaffold

المشروع يحتوي ملفات Android الأساسية. إذا كانت بيئة IDE تتطلب ملفات Gradle Wrapper أو `local.properties`، شغّل من جذر المشروع على بيئة Flutter:
```bash
flutter create --platforms=android --org com.izer --project-name izer_kid_voice_ai .
```
ثم تأكد أن `MainActivity.kt` و`AndroidManifest.xml` بقيا على إعداد Embedding V2 الموجودين في هذا المشروع.

## أوامر الفحص والبناء

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

مسار APK:
`build/app/outputs/flutter-apk/app-release.apk`

## الحد الأدنى

Android 6.0 (API 23) أو أحدث، مع ميكروفون.
