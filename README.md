# Music apk

Pemutar musik Flutter yang memakai **Audius API** (trending, pencarian, lagu full gratis dan legal, tanpa API key).

## Setup

1. Pasang Flutter, lalu jalankan `flutter create . --platforms=android` di folder ini (membuat folder `android/`).
2. Jalankan `flutter pub get`.
3. Di `android/app/src/main/AndroidManifest.xml`, tambahkan izin `<uses-permission android:name="android.permission.INTERNET"/>`.
4. Jalankan `flutter run` atau `flutter build apk --release`.

## Catatan

Audius tidak butuh API key. Cukup kirim `app_name` di tiap request.
