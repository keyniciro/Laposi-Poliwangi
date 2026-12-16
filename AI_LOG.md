# AI Usage Log – Kelompok (isi nama kelompok)

## Intan Ayudya – Bagian B (sisi mahasiswa) dan integrasi API

| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | 15-12 | Claude | Rancang alur dan halaman sisi mahasiswa (daftar, form, detail laporan) | Sebagian | awalnya disini saya mencoba memakai akun latihan yang sudah tertera username dan juga password nya. namun saya ingin saat demo nanti akunnya real time bukan default, jadi saya memutuskan memakai database yang sungguhan dengan API juga dan disambungkan di phpmyadmin |

| 2 | 15-12 | Claude | Panduan commit dan push per langkah ke GitHub kelompok | Ya | Saya menjalankan perintahnya sendiri dan memecah commit per fitur yang saya bikin|

| 3 | 15-12 | Claude | Hubungkan login dan laporan ke MySQL lewat API PHP | Sebagian | Kode API PHP dan ServiceAuthApi/ServiceLaporanApi dibuat dengan bantuan AI. Saya memasang ke ServBay, mengimpor tabel api_tokens, dan mengujinya sendiri |

| 4 | 15-12 | Claude | Perbaiki error "Server tidak dapat dihubungi" | Ya, setelah diperbaiki | Saran header CORS awalnya menggeser declare(strict_types=1) sehingga PHP error. Saya membaca pesan error di browser, memindahkan declare ke baris pertama, dan mengubah Web Protocol ServBay jadi HTTP. karena kan disarankan untuk menyalakan CORS nya, namun di servbay CORS nya berlogo diamond yang dimana ternyata berbayar, jadi saya menggunakan opsi lain |

| 5 | 15-12 | Claude | Cocokkan proyek dengan lembar penugasan dosen | Ya | Hasil bedah saya periksa ke kode. AI sempat salah menyebut widget test belum ada, padahal ada di gerbang_test.dart |

| 6 | 15-12 | Claude | Tambah fitur hapus laporan (aplikasi, test, dan rute API) | Sebagian | Hanya laporan berstatus menunggu milik sendiri yang bisa dihapus. Saya menjalankan flutter test (hasilnya lulus), menempel rute di index.php, setelah saya coba di tampilan web untuk menghapusnya, saya memeriksa barisnya, dan benar hilang di tabel reports.  |

| 7 | 15-12 | Claude | Tambah test MahasiswaViewModel dan AdminViewModel | Ya | Saya menjalankan flutter test (64 lulus)|

| 8 | 16-12 | Claude | Rombak struktur proyek ke MVVM sesuai lembar penugasan | (isi) | AI memindahkan file, membuat FakeRepository, memindahkan validasi ke ViewModel, dan menambah test. (isi perubahan/pemeriksaan saya) |

## Refleksi singkat

- Bagian yang paling banyak dibantu AI: menyambungkan web nya dengan API sehingga datanya bisa masuk ke phpmyadmin. sempat menjadi struggle karena di web bertuliskan server tidak bisa dihubungkan, jadi pengerjaan nya lumayan memakan waktu lama di bagian ini
- Kesalahan AI yang saya temukan dan perbaiki: 
- Hal yang saya pelajari: 
