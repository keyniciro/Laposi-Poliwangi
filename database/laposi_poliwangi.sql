-- ============================================================
-- Laposi Poliwangi: database aplikasi pengaduan fasilitas kampus
-- Untuk MySQL / MariaDB (XAMPP + phpMyAdmin).
--
-- Mengikuti ERD kelompok (7 tabel), diterjemahkan dari PostgreSQL:
--   SERIAL      -> INT AUTO_INCREMENT
--   UUID        -> CHAR(36)
--   TIMESTAMPTZ -> DATETIME
--   enum        -> ENUM(...)
-- Satu kolom TAMBAHAN di luar ERD: users.password (hash bcrypt),
-- dibutuhkan agar login bisa memeriksa kata sandi.
--
-- Aman diimpor ulang: tabel dibuat dengan IF NOT EXISTS dan data awal
-- memakai INSERT IGNORE. Untuk mengulang dari nol, hapus dulu database
-- laposi_poliwangi di phpMyAdmin, lalu impor file ini lagi.
-- ============================================================

CREATE DATABASE IF NOT EXISTS laposi_poliwangi
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE laposi_poliwangi;
SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- Tabel
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS users (
  id          CHAR(36)     NOT NULL,
  nama        VARCHAR(100) NOT NULL,
  nim_nip     VARCHAR(30)  NOT NULL,
  email       VARCHAR(150) NOT NULL,
  password    VARCHAR(255) NOT NULL,
  role        ENUM('mahasiswa','admin') NOT NULL DEFAULT 'mahasiswa',
  fakultas    VARCHAR(100) NULL,
  prodi       VARCHAR(100) NULL,
  no_hp       VARCHAR(20)  NULL,
  fcm_token   TEXT         NULL,
  created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_nim_nip (nim_nip),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS categories (
  id         INT          NOT NULL AUTO_INCREMENT,
  nama       VARCHAR(80)  NOT NULL,
  deskripsi  TEXT         NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_categories_nama (nama)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS locations (
  id           INT           NOT NULL AUTO_INCREMENT,
  nama_gedung  VARCHAR(100)  NOT NULL,
  lantai       VARCHAR(20)   NULL,
  ruangan      VARCHAR(100)  NULL,
  latitude     DECIMAL(9,6)  NULL,
  longitude    DECIMAL(9,6)  NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS reports (
  id               INT          NOT NULL AUTO_INCREMENT,
  user_id          CHAR(36)     NOT NULL,
  category_id      INT          NOT NULL,
  location_id      INT          NOT NULL,
  judul            VARCHAR(150) NOT NULL,
  deskripsi        TEXT         NOT NULL,
  tingkat_urgensi  ENUM('rendah','sedang','tinggi') NOT NULL DEFAULT 'sedang',
  status           ENUM('menunggu','diproses','selesai','ditolak') NOT NULL DEFAULT 'menunggu',
  is_anonim        TINYINT(1)   NOT NULL DEFAULT 0,
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_reports_user (user_id),
  KEY idx_reports_status (status),
  CONSTRAINT fk_reports_user     FOREIGN KEY (user_id)     REFERENCES users (id),
  CONSTRAINT fk_reports_category FOREIGN KEY (category_id) REFERENCES categories (id),
  CONSTRAINT fk_reports_location FOREIGN KEY (location_id) REFERENCES locations (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS report_updates (
  id          INT       NOT NULL AUTO_INCREMENT,
  report_id   INT       NOT NULL,
  admin_id    CHAR(36)  NOT NULL,
  status_baru ENUM('menunggu','diproses','selesai','ditolak') NOT NULL,
  catatan     TEXT      NULL,
  created_at  DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_updates_report (report_id),
  CONSTRAINT fk_updates_report FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE,
  CONSTRAINT fk_updates_admin  FOREIGN KEY (admin_id)  REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS report_photos (
  id         INT   NOT NULL AUTO_INCREMENT,
  report_id  INT   NOT NULL,
  url        TEXT  NOT NULL,
  PRIMARY KEY (id),
  KEY idx_photos_report (report_id),
  CONSTRAINT fk_photos_report FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS notifications (
  id          INT         NOT NULL AUTO_INCREMENT,
  user_id     CHAR(36)    NOT NULL,
  report_id   INT         NOT NULL,
  pesan       TEXT        NOT NULL,
  is_read     TINYINT(1)  NOT NULL DEFAULT 0,
  created_at  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_notif_user (user_id),
  CONSTRAINT fk_notif_user   FOREIGN KEY (user_id)   REFERENCES users (id)   ON DELETE CASCADE,
  CONSTRAINT fk_notif_report FOREIGN KEY (report_id) REFERENCES reports (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- Data awal (untuk percobaan)
-- Akun demo: NIM/NIP di bawah, kata sandi semuanya: latihan
-- ------------------------------------------------------------

INSERT IGNORE INTO users (id, nama, nim_nip, email, password, role) VALUES
 ('a1b2c3d4-0001-4000-8000-000000000001', 'Budi Santoso',  '2201001', 'budi@laposi.test',  '$2y$10$girnkdxFIKGFj6FuIXceL.GLOrE7dzuj2aboYEI7da1sbpUSwAJpq', 'mahasiswa'),
 ('a1b2c3d4-0002-4000-8000-000000000002', 'Sari Dewi',     '2201002', 'sari@laposi.test',  '$2y$10$girnkdxFIKGFj6FuIXceL.GLOrE7dzuj2aboYEI7da1sbpUSwAJpq', 'mahasiswa'),
 ('a1b2c3d4-0003-4000-8000-000000000003', 'Admin Sarpras', 'ADM001',  'admin@laposi.test', '$2y$10$girnkdxFIKGFj6FuIXceL.GLOrE7dzuj2aboYEI7da1sbpUSwAJpq', 'admin');

INSERT IGNORE INTO categories (id, nama, deskripsi) VALUES
 (1, 'Rusak',          'Fasilitas rusak karena pemakaian atau usia'),
 (2, 'Dirusak',        'Fasilitas sengaja dirusak'),
 (3, 'Disalahgunakan', 'Fasilitas dipakai di luar peruntukannya');

INSERT IGNORE INTO locations (id, nama_gedung) VALUES
 (1,  'Gedung GKT'),
 (2,  'Gedung Prata'),
 (3,  'Gedung GLT'),
 (4,  'Kantin'),
 (5,  'Area Parkir'),
 (6,  'Lab'),
 (7,  'Aula'),
 (8,  'Perpustakaan'),
 (9,  'Sekretariat'),
 (10, 'Lapangan'),
 (11, 'Mushola');

INSERT IGNORE INTO reports
 (id, user_id, category_id, location_id, judul, deskripsi, tingkat_urgensi, status, is_anonim, created_at) VALUES
 (1, 'a1b2c3d4-0001-4000-8000-000000000001', 1, 1, 'AC ruang kelas tidak dingin',
     'AC di ruang kelas mati sejak minggu lalu.', 'sedang', 'menunggu', 0, DATE_SUB(NOW(), INTERVAL 3 DAY)),
 (2, 'a1b2c3d4-0001-4000-8000-000000000001', 2, 6, 'Kursi laboratorium patah',
     'Tiga kursi di lab jaringan patah sandarannya.', 'tinggi', 'diproses', 0, DATE_SUB(NOW(), INTERVAL 6 DAY)),
 (3, 'a1b2c3d4-0002-4000-8000-000000000002', 3, 3, 'Proyektor dipakai kegiatan non-akademik',
     'Proyektor dipakai nonton film di luar jam kuliah.', 'rendah', 'selesai', 0, DATE_SUB(NOW(), INTERVAL 10 DAY)),
 (4, 'a1b2c3d4-0002-4000-8000-000000000002', 1, 2, 'Keran toilet bocor',
     'Keran wastafel toilet lantai 2 terus menetes.', 'sedang', 'menunggu', 1, DATE_SUB(NOW(), INTERVAL 1 DAY));

INSERT IGNORE INTO report_updates (id, report_id, admin_id, status_baru, catatan, created_at) VALUES
 (1, 2, 'a1b2c3d4-0003-4000-8000-000000000003', 'diproses', 'Sedang dijadwalkan teknisi.',
     DATE_SUB(NOW(), INTERVAL 5 DAY)),
 (2, 3, 'a1b2c3d4-0003-4000-8000-000000000003', 'selesai', 'Sudah ditegur dan dipasang pengumuman.',
     DATE_SUB(NOW(), INTERVAL 8 DAY));

INSERT IGNORE INTO notifications (id, user_id, report_id, pesan, is_read, created_at) VALUES
 (1, 'a1b2c3d4-0001-4000-8000-000000000001', 2, 'Laporan "Kursi laboratorium patah" sedang diproses.', 0, DATE_SUB(NOW(), INTERVAL 5 DAY)),
 (2, 'a1b2c3d4-0002-4000-8000-000000000002', 3, 'Laporan "Proyektor dipakai kegiatan non-akademik" sudah selesai.', 1, DATE_SUB(NOW(), INTERVAL 8 DAY));
