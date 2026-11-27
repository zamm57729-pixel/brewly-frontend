# Brewly App (Flutter)

Aplikasi Coffee Shop **Brewly**. Semua data (user, kategori, produk, transaksi)
diambil dan disimpan melalui REST API backend Node.js + MySQL di
`C:\src\brewly-backend`. Aplikasi ini **tidak** memakai data produk dummy dan
**tidak** menyimpan transaksi di local storage.

## 1. Jalankan backend dulu

Buka PowerShell:

```powershell
cd C:\src\brewly-backend
npm run dev
```

Pastikan `http://localhost:5000/api/test` menampilkan database `brewly_db`.

## 2. Jalankan aplikasi Flutter

```powershell
cd C:\src\brewly-app
flutter pub get
flutter devices
```

Pilih salah satu:

```powershell
# Chrome (paling cepat untuk demo)
flutter run -d chrome

# Android emulator
flutter run -d emulator-5554

# Windows desktop
flutter run -d windows
```

## 3. Alamat API

Diatur di `lib/config/api_config.dart`:

| Perangkat | Alamat |
|---|---|
| Chrome / Windows / iOS simulator | `http://localhost:5000` |
| Android emulator | `http://10.0.2.2:5000` |
| HP Android asli (satu WiFi) | `http://IP-KOMPUTER:5000` |

Untuk HP asli, ganti `ipKomputer` pada file tersebut dengan IP komputer kamu
(cek dengan `ipconfig`), lalu jalankan ulang aplikasi.

## 4. Akun untuk mencoba

Aplikasi punya halaman **Daftar**, jadi akun pertama bisa dibuat dari aplikasi.
Akun baru otomatis ber-role **kasir**.

Untuk mencoba fitur admin (kelola kategori & produk), jadikan akun itu admin
lewat MySQL:

```sql
UPDATE users SET role = 'admin' WHERE email = 'emailkamu@gmail.com';
```

Lalu buka tab **Profil → Muat Ulang Profil** (atau logout lalu login lagi).

## 5. Fitur

- Login, register, sesi JWT disimpan di SharedPreferences.
- Home: kategori dari API, pencarian produk (`?search=`), daftar produk.
- Detail produk, keranjang (state lokal), checkout.
- Pembayaran: cash, QRIS, transfer.
- Riwayat transaksi dan detail transaksi (kasir hanya miliknya, admin semua).
- Profil, logout.
- Admin: kelola kategori (CRUD) dan produk (CRUD + upload gambar).

## 6. Struktur folder

```
lib/
├── main.dart                 # titik masuk aplikasi + cek sesi
├── config/api_config.dart    # alamat backend
├── models/                   # user, category, product, order
├── services/
│   ├── api_service.dart      # semua request ke REST API
│   ├── session.dart          # simpan token di SharedPreferences
│   └── cart.dart             # keranjang (state lokal)
├── screens/                  # halaman aplikasi
├── widgets/                  # widget yang dipakai berulang
└── utils/                    # tema warna & format rupiah/tanggal
```

## 7. Pemeriksaan yang sudah dijalankan

```powershell
flutter analyze   # No issues found
flutter test      # All tests passed
flutter build web # berhasil
```
