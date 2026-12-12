# TemanSet (Flutter)

Rekomendasi teman berdasarkan kesamaan minat dengan operasi himpunan.

## Cara menjalankan

1. Pasang Flutter: https://docs.flutter.dev/get-started/install
2. Buat proyek kosong, di terminal:

   ```
   flutter create temanset
   cd temanset
   flutter pub add shared_preferences
   ```

3. Ganti isi folder `lib/` proyek itu dengan dua file ini:
   - `lib/main.dart`
   - `lib/logika_himpunan.dart`
4. Sambungkan HP (mode debugging USB) atau buka emulator, lalu:

   ```
   flutter run
   ```

   Untuk mencoba cepat di laptop: `flutter run -d chrome` atau `flutter run -d windows`.

## Membuat file APK untuk dibagikan

```
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Isi file

- `logika_himpunan.dart`: irisan, gabungan, persentase, pengurutan (tanpa tampilan).
- `main.dart`: tampilan (beranda, detail, tambah mahasiswa) dan maskot yang bergerak.
