# Lapor Fasilitas Kampus (Laposi Poliwangi)

## Anggota dan peran
| Nama | Peran MVVM | Folder |
|---|---|---|
| (isi) | Model & Data | lib/models, lib/data, test/repositories |
| (isi) | ViewModel | lib/viewmodels, lib/main.dart, test/viewmodels |
| (isi) | View | lib/views, lib/core, test/widgets |

## Menjalankan
1. Impor database/laposi_poliwangi.sql dan database/tambahan_api_tokens.sql.
2. Pasang folder api/ di server lokal (ServBay), salin config.example.php menjadi config.php.
3. `flutter pub get`
4. `flutter run -d edge --dart-define=API_URL=http://laposi-api.servbay.demo/index.php`

## Test
`flutter test`

## Screenshot
(tambahkan gambar aplikasi di sini)
