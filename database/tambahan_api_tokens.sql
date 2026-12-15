-- ============================================================
-- Tambahan untuk API: tabel token sesi login.
-- Impor SETELAH laposi_poliwangi.sql. Aman diimpor berulang.
-- Token asli tidak disimpan, hanya hash SHA-256-nya.
-- ============================================================
USE laposi_poliwangi;

CREATE TABLE IF NOT EXISTS api_tokens (
  token_hash  CHAR(64)  NOT NULL,
  user_id     CHAR(36)  NOT NULL,
  created_at  DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at  DATETIME  NOT NULL,
  PRIMARY KEY (token_hash),
  KEY idx_tokens_user (user_id),
  CONSTRAINT fk_tokens_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
