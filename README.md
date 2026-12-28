# Tani Cerdas — Flutter + SQLite

Aplikasi pencatatan pertanian sederhana dengan penyimpanan lokal SQLite.

## Fitur
- Tambah dan lihat tanaman beserta tanggal tanam dan perkiraan panen.
- Buat jadwal penyiraman/pemupukan dan pengingat notifikasi lokal.
- Catat hasil panen (tanggal, jumlah, satuan, dan catatan).
- Lihat serta tambah/perbarui harga komoditas secara manual.
- Data tersimpan di SQLite pada perangkat; tidak memerlukan server.

## Menjalankan
1. Pasang Flutter SDK dan Android Studio.
2. Ekstrak ZIP, buka folder `pertanian_flutter`.
3. Buat berkas platform Android standar dengan `flutter create . --platforms=android` (folder platform tidak disertakan agar ZIP tetap ringkas dan dapat dibuat ulang sesuai versi Flutter yang terpasang).
4. Pastikan izin `POST_NOTIFICATIONS` ditambahkan pada `android/app/src/main/AndroidManifest.xml` untuk Android 13+.
5. Jalankan `flutter pub get`.
6. Jalankan `flutter run` pada emulator/perangkat Android.

## Catatan notifikasi
- Aplikasi menginisialisasi zona waktu `Asia/Jakarta` untuk penjadwalan notifikasi.
- Pada Android 13+, izinkan notifikasi saat diminta sistem. Pengingat tetap bergantung pada izin notifikasi dan kebijakan penghemat baterai perangkat.
- Jadwal yang dibuat disimpan di SQLite. Notifikasi dijadwalkan saat jadwal dibuat; jika aplikasi dihapus datanya atau notifikasi dinonaktifkan, pengingat dapat hilang/tidak tampil.

## Struktur
- `lib/main.dart` — antarmuka dan alur aplikasi.
- `lib/database_helper.dart` — skema, inisialisasi, dan operasi SQLite.
- `lib/notification_service.dart` — notifikasi lokal terjadwal.

Harga komoditas merupakan contoh awal/manual, bukan harga pasar real-time. Perbarui sesuai informasi pasar setempat.
