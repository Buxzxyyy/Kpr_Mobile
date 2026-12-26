 Simulasi KPR


## Unduh APK

APK siap pasang tersedia di GitHub Releases:

- [Simulasi KPR v1.1.1](https://github.com/Buxzxyyy/Kpr_Mobile/releases/tag/v1.1.1)
- File: [Simulasi-KPR-Arang-1.1.1.apk](https://github.com/Buxzxyyy/Kpr_Mobile/releases/download/v1.1.1/Simulasi-KPR-Arang-1.1.1.apk)

Setelah diunduh di HP Android, buka file tersebut lalu izinkan instalasi dari sumber tidak dikenal.
Aplikasi Flutter untuk memperkirakan cicilan kredit rumah dan membandingkan dua skenario. Simulasi tersimpan di perangkat dan dapat digunakan tanpa koneksi internet.

| Identitas | Keterangan |
| --- | --- |
| Nama | I Putu Eka Juliarta |
| NIM | 2401020012 |
| Mata kuliah | Pemrograman Mobile (IF23P1903) |

## Menjalankan aplikasi

Siapkan Flutter stable 3.50.4 dengan Dart 3.14.4, Android SDK Platform 35 dan 36, Android NDK 28.2, serta CMake. Untuk menjalankan aplikasi, gunakan emulator atau ponsel Android 7 atau lebih baru. Dari folder proyek, jalankan:

```sh
flutter pub get
flutter run
```

Jalankan `flutter pub get` dari folder proyek sebelum langkah build supaya plugin Android untuk penyimpanan lokal terdaftar. Untuk membuat APK release:

```sh
flutter build apk --release
```

Setelah build berhasil, APK tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

## Cara menggunakan

1. Buka **Buat** dan masukkan harga rumah, uang muka, tenor, bunga per tahun, dan penghasilan bulanan.
2. Hitung cicilan. Periksa status kelayakan dan buka jadwal amortisasi untuk melihat bunga, pokok, dan sisa pinjaman per bulan.
3. Simpan skenario. Buka skenario dari daftar untuk melihat, mengubah, atau menghapusnya.
4. Buka **Bandingkan** dan pilih dua simulasi tersimpan untuk melihat perbedaan angsuran dan total bunga.

## Navigasi dan animasi

Pilih **Simulasi** atau **Bandingkan** dari navbar bawah. Tombol bulat **Buat** membuka formulir. Animasi perpindahan, hasil, dan grafik mengikuti pengaturan kurangi gerakan pada perangkat.

## Aturan bisnis dan pengujian

Aplikasi memakai metode anuitas. Pokok pinjaman adalah harga rumah dikurangi uang muka. Uang muka minimal 10% dan tenor 5 sampai 25 tahun. Angsuran dibulatkan ke rupiah terdekat. Jika angsuran melebihi 30% penghasilan bulanan, statusnya **Tidak layak**. Untuk bunga 0%, pokok dibagi jumlah bulan. Jadwal memperhitungkan pembulatan Rupiah hingga pinjaman lunas.

Logika KPR berada di [mortgage_calculator.dart](lib/services/mortgage_calculator.dart). Untuk latihan tanya jawab, ubah konstanta batas kelayakan dan jalankan tes. Perbarui ekspektasi tes batas bila aturan baru memang dikehendaki.

```sh
flutter analyze
flutter test
```

## Tangkapan layar

Diambil dari widget aplikasi Flutter pada ukuran layar ponsel saat menjalankan alur demo dengan data contoh.

<img src="docs/screenshots/01-daftar.png" alt="Daftar simulasi" width="215">
<img src="docs/screenshots/02-formulir.png" alt="Formulir KPR" width="215">
<img src="docs/screenshots/03-hasil.png" alt="Hasil simulasi" width="215">
<img src="docs/screenshots/04-amortisasi.png" alt="Jadwal amortisasi" width="215">
<img src="docs/screenshots/05-perbandingan.png" alt="Perbandingan dua simulasi" width="215">
