# Music apk

Pemutar musik Flutter yang memakai **Audius API** (trending, pencarian, lagu full gratis dan legal, tanpa API key).

## Build APK tanpa komputer

Repo ini punya GitHub Actions (`.github/workflows/build.yml`) yang membuat folder `android/`, menambah izin internet, dan membuild APK otomatis.

1. Push project ke GitHub (branch `main`).
2. Buka tab **Actions**, pilih **Build APK**, lalu **Run workflow** (juga jalan otomatis tiap push).
3. Setelah hijau, buka run-nya, download artifact **music-apk**, ekstrak, lalu install `app-release.apk`.

## Build manual di komputer

1. `flutter create . --platforms=android`
2. Tambahkan izin `INTERNET` di `android/app/src/main/AndroidManifest.xml`
3. `flutter pub get` lalu `flutter build apk --release`
