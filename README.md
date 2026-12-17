# Music apk

Pemutar musik Flutter dengan dua sumber lagu full yang gratis dan legal:

- **Audius**: tanpa API key.
- **Jamendo**: butuh Client ID gratis dari https://devportal.jamendo.com. Client ID diisi di `lib/services/jamendo_service.dart`. Client Secret tidak dibutuhkan dan jangan ditaruh di kode.

## Fitur

- Tab Jelajah (trending per genre dan periode), Cari, dan Favorit (disimpan di HP)
- Tombol Acak: genre dan periode dipilih acak, urutan lagu diacak, langsung diputar
- Filter kualitas: potongan pendek, mix panjang, podcast, tanpa cover, dan duplikat dibuang
- Pencarian gabungan Audius dan Jamendo
- Mini player dan layar pemutar penuh dengan antrean lagu
- Hemat data otomatis di data seluler (atau manual): daftar 15 lagu, antrean 5 lagu, Jamendo 96 kbps
- Cache lagu dan cover di disk, jadi putar ulang tidak memakai kuota

## Build APK tanpa komputer

Repo ini punya GitHub Actions (`.github/workflows/build.yml`) yang membuat folder `android/`, menambah izin internet, dan membuild APK otomatis.

1. Push project ke GitHub (branch `main`).
2. Buka tab **Actions**, pilih **Build APK**, lalu **Run workflow** (juga jalan otomatis tiap push).
3. Setelah hijau, buka run-nya, download artifact **music-apk**, ekstrak, lalu install `app-release.apk`.

## Build manual di komputer

1. `flutter create . --platforms=android`
2. Tambahkan izin `INTERNET` di `android/app/src/main/AndroidManifest.xml`
3. `flutter pub get` lalu `flutter build apk --release`
