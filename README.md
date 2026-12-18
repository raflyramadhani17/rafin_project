# RAFIN (Rafly Finance)

Aplikasi pengelolaan keuangan pribadi (Flutter + Dart + SQLite).
**Tahap 1:** konsep desain, Splash Screen, Dashboard, dan struktur folder.
Detail desain ada di [`docs/KONSEP_DESAIN.md`](docs/KONSEP_DESAIN.md).

## Cara Menjalankan (pertama kali)

Folder ini berisi kode Dart. Folder `android/` dibuat otomatis oleh Flutter, jadi jalankan di dalam folder `rafin`:

```bash
flutter create . --project-name rafin --platforms=android
flutter pub get
flutter run
```

Catatan:
- `flutter create .` tidak menimpa file `lib/` dan `pubspec.yaml` yang sudah ada. Kalau diminta, pilih jangan timpa.
- Pastikan emulator Android menyala atau HP tersambung (cek: `flutter devices`).
- Cek instalasi: `flutter doctor`.

## Isi Tahap 1
- Splash Screen dengan logo RAFIN (animasi fade + scale)
- Dashboard: saldo (bisa disembunyikan), pemasukan, pengeluaran, menu cepat, ringkasan anggaran, transaksi terbaru
- Bottom navigation: Beranda, Riwayat, Statistik, Profil
- Data awal (contoh) ada di `lib/data/dummy_data.dart`

## Fitur Tambahan
| Fitur | Letak | Catatan |
|---|---|---|
| Multi Wallet | Beranda > Dompet | Tunai, rekening bank, e-wallet. Dompet yang sudah dipakai tidak bisa dihapus. |
| Transfer Antar Dompet | Beranda > Transfer | Tidak dihitung sebagai pemasukan/pengeluaran. Saldo asal harus cukup. |
| Utang & Piutang | Beranda > Utang | Bisa dibayar sebagian. Pilih dompet atau "Hanya catat". Tidak masuk pemasukan/pengeluaran. |
| Transaksi Berulang | Beranda > Berulang | Harian sampai tahunan, bisa dibatasi jumlahnya (cicilan) dan dijeda. |
| Kalender Keuangan | Beranda > Kalender | Transaksi tercatat, jadwal berikutnya, dan jatuh tempo. |

Ikut dibuat karena dibutuhkan fitur di atas: form tambah pemasukan/pengeluaran dan halaman Riwayat.

Catatan:
- Data disimpan di perangkat dengan `shared_preferences` (belum SQLite). Lapisan simpan ada di `lib/services/finance_storage.dart` sehingga mudah diganti.
- Transaksi berulang dibuat saat aplikasi dibuka atau kembali aktif (tidak berjalan di latar belakang). Jadwal yang terlewat akan disusulkan.
- Saat pertama dibuka, aplikasi berisi data contoh. Hapus lewat Dompet > menu titik tiga > "Mulai dari kosong".

Tes logika: `flutter test`.

## Fitur Baru: Statistik, Anggaran, Riwayat

| Fitur | Letak | Catatan |
|---|---|---|
| Statistik | Tab Statistik, atau Beranda > Statistik | Pilih Harian / Mingguan / Bulanan / Tahunan, geser periode dengan panah. Grafik batang pemasukan vs pengeluaran (ketuk batang untuk memilih periode), grafik donat pengeluaran per kategori, total pemasukan, pengeluaran, saldo bersih, kategori terbesar, dan perbandingan bulan ini dengan bulan lalu. Transfer dan utang/piutang tidak dihitung. |
| Anggaran Bulanan | Beranda > Anggaran (atau ketuk kartu anggaran) | Anggaran untuk semua pengeluaran dan/atau per kategori. Progress bar berubah oranye di 80% dan merah di 100%. Terhitung otomatis dari transaksi pengeluaran. Peringatan muncul sebagai dialog saat menyimpan transaksi yang membuat anggaran mencapai 80% atau 100%. Batas berlaku setiap bulan sampai diubah; panah bulan di halaman Anggaran untuk melihat pemakaian bulan lain. |
| Edit transaksi | Riwayat > ketuk transaksi > Edit Transaksi | Saldo dompet dan anggaran ikut dihitung ulang. |
| Hapus transaksi | Ikon tempat sampah di tiap baris Riwayat, tombol Hapus di halaman detail, atau tekan lama | Selalu ada konfirmasi. |
| Detail transaksi | Ketuk transaksi di Riwayat atau Beranda | Jenis, kategori, tanggal, dompet, sumber (manual / otomatis dari jadwal berulang). |
| Cari & filter | Riwayat | Kolom cari (nama, kategori, dompet, nominal, beberapa kata sekaligus), chip jenis (Semua / Pemasukan / Pengeluaran / Transfer), dan tombol filter untuk tanggal (cepat atau rentang kustom), kategori, dan dompet. |

Catatan:
- Grafik dibuat sendiri dengan widget Flutter dan `CustomPainter`, jadi tidak perlu paket baru dan `pubspec.yaml` tidak berubah.
- Saat filter kategori dipakai, transfer dan utang/piutang disembunyikan karena tidak punya kategori.
- Data lama otomatis kompatibel. Jika belum punya anggaran, dibuatkan satu anggaran bulanan Rp3.000.000 (sama dengan batas yang sebelumnya tertulis di kode); ubah atau hapus di halaman Anggaran.
- Tes baru: `test/budget_test.dart`, `test/finance_stats_test.dart`, `test/transaction_filter_test.dart`.

## Build APK Rilis

1. Pastikan **drive C: punya ruang kosong minimal 10 GB** (build sebelumnya gagal karena disk penuh dan RAM habis).
2. Tutup Chrome / aplikasi berat lain.
3. Klik dua kali `build_apk.bat`, atau jalankan:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`. Kirim file itu ke HP lalu pasang (izinkan "Instal aplikasi tidak dikenal").
`build_apk_kecil.bat` membuat APK per arsitektur (lebih kecil); untuk HP sekarang pakai `app-arm64-v8a-release.apk`.

Info aplikasi: nama **RAFIN**, ID `com.raflyfinance.rafin`, versi dari `pubspec.yaml` (`version: 0.1.0+1`; naikkan angka setelah `+` setiap rilis baru).

### Tanda tangan rilis (wajib jika mau upload ke Play Store)
Tanpa langkah ini APK ditandatangani kunci debug: tetap bisa dipasang dan dibagikan, tapi tidak bisa diunggah ke Play Store.

```bash
keytool -genkey -v -keystore C:\Users\<nama>\rafin-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias rafin
```

Lalu buat `android/key.properties` (jangan dibagikan):

```
storePassword=<password>
keyPassword=<password>
keyAlias=rafin
storeFile=C:\\Users\\<nama>\\rafin-release.jks
```

Simpan file .jks dan password baik-baik: kalau hilang, aplikasi tidak bisa diperbarui di Play Store.

### Catatan import Material
Kode memakai `package:flutter/material.dart`. Jangan jalankan migrasi `dart fix` ke `material_ui` kecuali sekaligus menambahkan paket `material_ui` di `pubspec.yaml`; kalau tidak, muncul error seperti `mounted` / `setState` tidak dikenal.

## Menjalankan di Web tanpa Data Hilang

`flutter run -d chrome` membuka Chrome dengan profil sementara dan port acak, jadi data (localStorage) hilang setiap dijalankan ulang. Pakai ini:

```bash
flutter run -d web-server --web-port 8080
```

lalu buka `http://localhost:8080` di Chrome biasa. Port harus selalu sama (8080), karena data web disimpan per alamat.
Atau klik dua kali `run_web.bat` (Windows), atau pilih "RAFIN Web (data tersimpan)" di VS Code (Run and Debug).
Hot reload: tekan `r` di terminal lalu refresh browser. Di HP Android data sudah otomatis tersimpan.

## Fitur Baru: Struk PDF & Profil Akun

| Fitur | Letak | Catatan |
|---|---|---|
| Catatan transaksi | Form Tambah/Edit Transaksi > Catatan (opsional) | Maks. 200 karakter, tampil di detail dan struk. |
| Struk PDF | Detail transaksi > **Lihat Struk PDF** (atau ikon struk di kanan atas) | Berisi logo RAFIN, nomor transaksi (`RFN-YYYYMMDD-000123`), tanggal, jenis, kategori, nominal, dompet, sumber, catatan, dan nama pemilik. |
| Simpan / Bagikan / Cetak | Halaman Struk | **Simpan** membuka dialog simpan file (pilih folder, mis. Download). **Bagikan** membuka menu bagikan Android (WhatsApp, Drive, email, dll). Ikon printer untuk cetak. |
| Profil Akun | Tab Profil | Kartu akun (avatar inisial, nama, email, HP), ringkasan (jumlah transaksi, dompet, saldo bersih bulan ini), pintasan ke Dompet/Anggaran/Berulang/Utang/Kalender, Tentang RAFIN, dan hapus semua data keuangan. |
| Edit Profil | Profil > ikon pensil atau menu Edit Profil | Nama (wajib), email dan nomor HP (opsional, divalidasi), 6 pilihan warna avatar. Nama dipakai di sapaan Beranda dan struk. |

Paket baru (sudah ditulis di `pubspec.yaml`, cukup jalankan `flutter pub get`):
- `pdf`: membuat struk
- `printing`: pratinjau, bagikan, cetak
- `file_picker`: menyimpan file PDF

Catatan:
- Font bawaan PDF hanya huruf Latin, jadi emoji di judul/catatan dihilangkan di struk (di aplikasi tetap tampil).
- Data lama tetap terbaca: transaksi lama tanpa catatan, dan profil awal bernama "Rafly" (sama seperti sapaan sebelumnya). Ganti lewat Edit Profil.
- "Hapus Semua Data Keuangan" di Profil tidak menghapus profil.
- Tes baru: `test/receipt_profile_test.dart`, ditambah tes tab Profil di `test/widget_test.dart`.

## Urutan Membaca Kode (untuk pemula)
1. `lib/main.dart`: titik mulai
2. `lib/core/theme/`: warna dan tema
3. `lib/screens/splash/splash_screen.dart`
4. `lib/screens/main/main_shell.dart`
5. `lib/screens/dashboard/dashboard_screen.dart`
6. `lib/widgets/`: potongan tampilan yang dipakai ulang
