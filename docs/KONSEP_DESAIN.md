# RAFIN (Rafly Finance) — Konsep Desain

## 1. Gaya Visual
Modern, minimalis, elegan, profesional ala aplikasi fintech.
Banyak ruang kosong, sudut membulat (16–24 px), bayangan lembut, ikon rounded.

## 2. Palet Warna
| Nama | Hex | Dipakai untuk |
|---|---|---|
| Dark Green | `#064E3B` | Kartu saldo, splash, teks penting |
| Emerald Dark | `#059669` | Tombol, ikon aktif |
| Emerald | `#10B981` | Aksen, pemasukan, progress |
| Mint | `#D1FAE5` | Latar ikon, indikator navigasi |
| Putih | `#FFFFFF` | Kartu, bottom bar |
| Background | `#F6FBF9` | Latar halaman |
| Merah | `#EF4444` | Pengeluaran / peringatan anggaran |

Semua warna ada di `lib/core/theme/app_colors.dart`.

## 3. Tipografi & Komponen
- Font bawaan Material 3 (bersih, tanpa tambahan paket).
- Judul tebal (w700–w800), keterangan abu-hijau (`#6B7F77`).
- Kartu putih + border tipis `#E3EFEA`, radius 18–24.
- Pemasukan = hijau dengan tanda `+`, pengeluaran = merah dengan tanda `-`.

## 4. Alur Halaman (target akhir)
```
Splash → Login / Register → MainShell (bottom nav)
                              ├─ Beranda (Dashboard)
                              ├─ Riwayat Transaksi
                              ├─ Statistik (grafik)
                              └─ Profil
Dari Beranda: Tambah Pemasukan, Tambah Pengeluaran, Anggaran Bulanan
```

## 5. Wireframe Halaman Utama (Dashboard)
```
┌───────────────────────────────┐
│ (R) Selamat datang,       [🔔] │
│     Rafly                      │
│                                │
│ ╔═══════════════════════════╗ │
│ ║ Total Saldo           👁  ║ │
│ ║ Rp 4.790.000              ║ │
│ ║ [↓ Pemasukan][↑ Pengeluaran]║│
│ ╚═══════════════════════════╝ │
│                                │
│  [↙]    [↗]     [💰]    [📊]   │
│ Pemasuk Pengelu Anggaran Statis│
│                                │
│ ┌ Anggaran Bulan Ini   72% ─┐ │
│ │ ███████████░░░░░          │ │
│ └───────────────────────────┘ │
│                                │
│ Transaksi Terbaru  Lihat semua │
│ [🍴] Makan Siang      -Rp45rb  │
│ [🚌] Ongkos Bus       -Rp25rb  │
│ ...                            │
│                                │
│ [Beranda][Riwayat][Statistik][Profil] │
└───────────────────────────────┘
                      [+ Transaksi]
```

## 6. Struktur Folder
```
rafin/
├── pubspec.yaml              # daftar paket & aset
├── analysis_options.yaml     # aturan lint
├── assets/images/            # gambar (nanti)
├── docs/                     # dokumen desain
├── test/widget_test.dart     # tes dasar
└── lib/
    ├── main.dart             # titik awal aplikasi
    ├── core/
    │   ├── theme/            # app_colors.dart, app_theme.dart
    │   └── utils/            # formatters.dart, category_icons.dart
    ├── models/               # transaction_model.dart
    ├── data/                 # dummy_data.dart (sementara)
    ├── database/             # (tahap SQLite) DB helper
    ├── services/             # (nanti) logika auth, dll
    ├── widgets/              # komponen yang dipakai ulang
    └── screens/
        ├── splash/           # ✅ splash_screen.dart
        ├── main/             # ✅ main_shell.dart (bottom nav)
        ├── dashboard/        # ✅ dashboard_screen.dart
        ├── common/           # ✅ placeholder_screen.dart
        ├── auth/             # (nanti) login & register
        ├── transactions/     # (nanti) tambah & riwayat
        ├── statistics/       # (nanti) grafik
        ├── budget/           # (nanti) anggaran
        └── profile/          # (nanti) profil
```
Folder bertanda "(nanti)" sudah disiapkan kosong (`.gitkeep`).

Tambahan: `services/` (finance_store, finance_storage, finance_scope) dan folder layar `wallets/`, `transfer/`, `debts/`, `recurring/`, `calendar/`, serta `transactions/` (form & riwayat). Di Beranda ada baris menu kedua: Dompet, Transfer, Utang, Berulang, Kalender.

## 7. Aturan Sederhana Agar Kode Mudah Dipahami
- 1 file = 1 tugas (screen, widget, atau model).
- Warna hanya dari `AppColors`, jangan tulis hex di mana-mana.
- Tampilan (`screens`, `widgets`) dipisah dari data (`models`, `database`).

## 8. Roadmap Tahap
1. **Tahap 1 (ini):** konsep desain, splash, dashboard (data contoh), struktur folder.
2. Tahap 2: SQLite + tambah transaksi + riwayat.
3. Tahap 3: Login/Register + profil.
4. Tahap 4: Statistik (grafik `fl_chart`) + anggaran bulanan.
5. Tahap 5: Poles UI, validasi, tes.
