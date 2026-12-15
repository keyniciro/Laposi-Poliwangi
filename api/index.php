<?php
declare(strict_types=1);

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') { http_response_code(204); exit; };

/**
 * API Laposi Poliwangi (PHP + MySQL/MariaDB).
 * Rute lewat query string: index.php?r=<rute>, supaya jalan di web server
 * apa pun tanpa aturan rewrite. Bentuk JSON mengikuti kontrak Service di
 * aplikasi Flutter (lib/data/service_auth.dart dan service_laporan.dart).
 */

$cfg = require __DIR__ . '/config.php';
date_default_timezone_set($cfg['zona_waktu']);

// ---------- CORS (dibutuhkan Flutter web di Chrome/Edge) ----------
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Token');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Content-Type: application/json; charset=utf-8');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

// ---------- bantuan ----------
final class Galat extends Exception
{
    public function __construct(public int $kode, string $pesan)
    {
        parent::__construct($pesan);
    }
}

function keluarkan(mixed $data, int $kode = 200): never
{
    http_response_code($kode);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function db(array $cfg): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
            $cfg['db_host'], $cfg['db_port'], $cfg['db_name']);
        $pdo = new PDO($dsn, $cfg['db_user'], $cfg['db_pass'], [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
        $pdo->exec("SET time_zone = '+07:00'");
    }
    return $pdo;
}

function isian(): array
{
    $mentah = file_get_contents('php://input');
    if ($mentah === '' || $mentah === false) return [];
    $d = json_decode($mentah, true);
    if (!is_array($d)) throw new Galat(422, 'Isian bukan JSON yang valid.');
    return $d;
}

function teks(mixed $v): string
{
    return is_string($v) ? trim($v) : '';
}

function uuid(): string
{
    $b = random_bytes(16);
    $b[6] = chr((ord($b[6]) & 0x0f) | 0x40);
    $b[8] = chr((ord($b[8]) & 0x3f) | 0x80);
    $h = bin2hex($b);
    return sprintf('%s-%s-%s-%s-%s', substr($h, 0, 8), substr($h, 8, 4),
        substr($h, 12, 4), substr($h, 16, 4), substr($h, 20, 12));
}

function iso(string $dt): string
{
    return (new DateTimeImmutable($dt))->format('c');
}

function tokenDariHeader(): ?string
{
    $h = $_SERVER['HTTP_AUTHORIZATION']
        ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
        ?? '';
    if ($h === '' && function_exists('getallheaders')) {
        foreach (getallheaders() as $k => $v) {
            if (strcasecmp($k, 'Authorization') === 0) $h = $v;
        }
    }
    if (preg_match('/^Bearer\s+(\S+)$/i', $h, $m)) return $m[1];
    return $_SERVER['HTTP_X_TOKEN'] ?? null;
}

function buatToken(PDO $pdo, array $cfg, string $userId): string
{
    $token = bin2hex(random_bytes(32));
    $pdo->prepare('INSERT INTO api_tokens (token_hash, user_id, expires_at)
                   VALUES (?, ?, DATE_ADD(NOW(), INTERVAL ? DAY))')
        ->execute([hash('sha256', $token), $userId, (int)$cfg['masa_token_hari']]);
    return $token;
}

/** Pengguna dari token, atau 401. Server yang menentukan siapa dan perannya. */
function penggunaSaatIni(PDO $pdo): array
{
    $token = tokenDariHeader();
    if ($token === null) throw new Galat(401, 'Belum masuk.');
    $st = $pdo->prepare('SELECT u.id, u.nama, u.role FROM api_tokens t
                         JOIN users u ON u.id = t.user_id
                         WHERE t.token_hash = ? AND t.expires_at > NOW()');
    $st->execute([hash('sha256', $token)]);
    $u = $st->fetch();
    if (!$u) throw new Galat(401, 'Sesi tidak sah atau berakhir.');
    return ['id' => $u['id'], 'nama' => $u['nama'], 'peran' => $u['role']];
}

function wajibPeran(array $p, string $peran): void
{
    if ($p['peran'] !== $peran) throw new Galat(403, 'Tidak berhak.');
}

function urlDasar(): string
{
    $https = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || ($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '') === 'https';
    $dir = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/');
    return ($https ? 'https' : 'http') . '://' . $_SERVER['HTTP_HOST'] . $dir . '/';
}

// ---------- pemetaan baris database -> bentuk JSON untuk Flutter ----------

const SQL_LAPORAN = "
  SELECT r.id, r.judul, r.deskripsi, r.status, r.created_at, r.user_id,
         LOWER(c.nama) AS kategori,
         l.nama_gedung, l.lantai, l.ruangan,
         u.nama AS pelapor_nama,
         (SELECT p.url FROM report_photos p WHERE p.report_id = r.id
           ORDER BY p.id LIMIT 1) AS foto,
         (SELECT ru.catatan FROM report_updates ru WHERE ru.report_id = r.id
           ORDER BY ru.id DESC LIMIT 1) AS tanggapan
  FROM reports r
  JOIN categories c ON c.id = r.category_id
  JOIN locations  l ON l.id = r.location_id
  JOIN users      u ON u.id = r.user_id";

function petakanLaporan(array $b): array
{
    $lokasi = [$b['nama_gedung']];
    if (($b['lantai'] ?? '') !== '' && $b['lantai'] !== null) $lokasi[] = 'Lt. ' . $b['lantai'];
    if (($b['ruangan'] ?? '') !== '' && $b['ruangan'] !== null) $lokasi[] = $b['ruangan'];
    $foto = $b['foto'];
    if ($foto !== null && !preg_match('#^https?://#', $foto)) $foto = urlDasar() . $foto;
    return [
        'id' => (string)$b['id'],
        'judul' => $b['judul'],
        'deskripsi' => $b['deskripsi'],
        'kategori' => $b['kategori'],
        'lokasi' => implode(', ', $lokasi),
        'fotoPath' => $foto,
        'status' => $b['status'],
        'tanggapanAdmin' => $b['tanggapan'],
        'pelaporId' => $b['user_id'],
        'pelaporNama' => $b['pelapor_nama'],
        'dibuat' => iso($b['created_at']),
    ];
}

function ambilLaporan(PDO $pdo, int $id): array
{
    $st = $pdo->prepare(SQL_LAPORAN . ' WHERE r.id = ?');
    $st->execute([$id]);
    $b = $st->fetch();
    if (!$b) throw new Galat(404, 'Laporan tidak ditemukan.');
    return $b;
}

/** "Gedung GKT, R. 204" -> id baris locations (dipakai ulang bila sudah ada). */
function idLokasi(PDO $pdo, string $teksLokasi): int
{
    $bagian = array_map('trim', explode(',', $teksLokasi, 2));
    $gedung = $bagian[0];
    $detail = $bagian[1] ?? '';
    if ($gedung === '' || mb_strlen($gedung) > 100 || mb_strlen($detail) > 100) {
        throw new Galat(422, 'Lokasi tidak valid.');
    }
    $st = $pdo->prepare("SELECT id FROM locations
                         WHERE nama_gedung = ? AND COALESCE(ruangan, '') = ? LIMIT 1");
    $st->execute([$gedung, $detail]);
    $ada = $st->fetchColumn();
    if ($ada !== false) return (int)$ada;
    $pdo->prepare('INSERT INTO locations (nama_gedung, ruangan) VALUES (?, ?)')
        ->execute([$gedung, $detail === '' ? null : $detail]);
    return (int)$pdo->lastInsertId();
}

function simpanFoto(array $cfg, string $base64): string
{
    $biner = base64_decode($base64, true);
    if ($biner === false || $biner === '') throw new Galat(422, 'Foto tidak valid.');
    if (strlen($biner) > $cfg['maks_foto_byte']) throw new Galat(413, 'Foto terlalu besar.');
    $mime = (new finfo(FILEINFO_MIME_TYPE))->buffer($biner);
    $ekstensi = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'][$mime] ?? null;
    if ($ekstensi === null) throw new Galat(422, 'Foto harus JPG, PNG, atau WEBP.');
    $nama = bin2hex(random_bytes(16)) . '.' . $ekstensi;
    $folder = __DIR__ . '/uploads';
    if (!is_dir($folder)) mkdir($folder, 0755, true);
    if (file_put_contents($folder . '/' . $nama, $biner) === false) {
        throw new Galat(500, 'Foto gagal disimpan.');
    }
    return 'uploads/' . $nama;
}

// ---------- rute ----------

try {
    $pdo = db($cfg);
    $rute = $_GET['r'] ?? '';
    $metode = $_SERVER['REQUEST_METHOD'];

    switch ($rute) {
        case 'auth/daftar': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $d = isian();
            $nama = teks($d['nama'] ?? null);
            $nim = teks($d['nim_nip'] ?? null);
            $email = strtolower(teks($d['email'] ?? null));
            $sandi = is_string($d['sandi'] ?? null) ? $d['sandi'] : '';
            if ($nama === '' || mb_strlen($nama) > 100 || $nim === '' || strlen($nim) > 30
                || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 150
                || strlen($sandi) < 6 || strlen($sandi) > 72) {
                throw new Galat(422, 'Isian tidak valid (sandi minimal 6 karakter).');
            }
            $cek = $pdo->prepare('SELECT 1 FROM users WHERE nim_nip = ? OR email = ?');
            $cek->execute([$nim, $email]);
            if ($cek->fetchColumn()) throw new Galat(409, 'NIM/NIP atau email sudah terdaftar.');
            $id = uuid();
            // Pendaftaran publik SELALU menjadi mahasiswa. Admin dibuat manual di database.
            $pdo->prepare("INSERT INTO users (id, nama, nim_nip, email, password, role)
                           VALUES (?, ?, ?, ?, ?, 'mahasiswa')")
                ->execute([$id, $nama, $nim, $email, password_hash($sandi, PASSWORD_BCRYPT)]);
            keluarkan([
                'token' => buatToken($pdo, $cfg, $id),
                'id' => $id, 'nama' => $nama, 'peran' => 'mahasiswa',
            ], 201);
        }

        case 'auth/masuk': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $d = isian();
            $nama = teks($d['nama'] ?? null);
            $sandi = is_string($d['sandi'] ?? null) ? $d['sandi'] : '';
            $st = $pdo->prepare('SELECT id, nama, role, password FROM users
                                 WHERE nim_nip = ? OR email = ? LIMIT 1');
            $st->execute([$nama, strtolower($nama)]);
            $u = $st->fetch();
            // Pesan sama untuk akun tidak ada dan sandi salah.
            if (!$u || !password_verify($sandi, $u['password'])) throw new Galat(401, 'Login gagal.');
            keluarkan([
                'token' => buatToken($pdo, $cfg, $u['id']),
                'id' => $u['id'], 'nama' => $u['nama'], 'peran' => $u['role'],
            ]);
        }

        case 'auth/profil': {
            keluarkan(penggunaSaatIni($pdo));
        }

        case 'auth/keluar': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $token = tokenDariHeader();
            if ($token !== null) {
                $pdo->prepare('DELETE FROM api_tokens WHERE token_hash = ?')
                    ->execute([hash('sha256', $token)]);
            }
            keluarkan(['ok' => true]);
        }

        case 'laporan/saya': {
            $p = penggunaSaatIni($pdo);
            $st = $pdo->prepare(SQL_LAPORAN . ' WHERE r.user_id = ? ORDER BY r.created_at DESC, r.id DESC');
            $st->execute([$p['id']]);
            keluarkan(array_map('petakanLaporan', $st->fetchAll()));
        }

        case 'laporan/semua': {
            wajibPeran(penggunaSaatIni($pdo), 'admin');
            $st = $pdo->query(SQL_LAPORAN . ' ORDER BY r.created_at DESC, r.id DESC');
            keluarkan(array_map('petakanLaporan', $st->fetchAll()));
        }

        case 'laporan/detail': {
            $p = penggunaSaatIni($pdo);
            $b = ambilLaporan($pdo, (int)($_GET['id'] ?? 0));
            if ($p['peran'] !== 'admin' && $b['user_id'] !== $p['id']) throw new Galat(403, 'Tidak berhak.');
            keluarkan(petakanLaporan($b));
        }

        case 'laporan/kirim': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $p = penggunaSaatIni($pdo);
            wajibPeran($p, 'mahasiswa');
            $d = isian();
            $judul = teks($d['judul'] ?? null);
            $deskripsi = teks($d['deskripsi'] ?? null);
            $lokasi = teks($d['lokasi'] ?? null);
            $kategori = teks($d['kategori'] ?? null);
            if ($judul === '' || mb_strlen($judul) > 150 || $deskripsi === '' || $lokasi === '') {
                throw new Galat(422, 'Isian tidak lengkap.');
            }
            $st = $pdo->prepare('SELECT id FROM categories WHERE LOWER(nama) = ?');
            $st->execute([strtolower($kategori)]);
            $kategoriId = $st->fetchColumn();
            if ($kategoriId === false) throw new Galat(422, 'Kategori tidak valid.');
            $urlFoto = null;
            if (!empty($d['fotoBase64']) && is_string($d['fotoBase64'])) {
                $urlFoto = simpanFoto($cfg, $d['fotoBase64']);
            }
            $pdo->beginTransaction();
            try {
                $lokasiId = idLokasi($pdo, $lokasi);
                $pdo->prepare('INSERT INTO reports (user_id, category_id, location_id, judul, deskripsi)
                               VALUES (?, ?, ?, ?, ?)')
                    ->execute([$p['id'], $kategoriId, $lokasiId, $judul, $deskripsi]);
                $idBaru = (int)$pdo->lastInsertId();
                if ($urlFoto !== null) {
                    $pdo->prepare('INSERT INTO report_photos (report_id, url) VALUES (?, ?)')
                        ->execute([$idBaru, $urlFoto]);
                }
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                if ($urlFoto !== null) @unlink(__DIR__ . '/' . $urlFoto);
                throw $e;
            }
            keluarkan(petakanLaporan(ambilLaporan($pdo, $idBaru)), 201);
        }

        case 'laporan/tanggapi': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $p = penggunaSaatIni($pdo);
            wajibPeran($p, 'admin');
            $id = (int)($_GET['id'] ?? 0);
            $laporan = ambilLaporan($pdo, $id);
            $d = isian();
            $status = teks($d['status'] ?? null);
            $tanggapan = teks($d['tanggapan'] ?? null);
            if (!in_array($status, ['diproses', 'selesai', 'ditolak'], true) || $tanggapan === '') {
                throw new Galat(422, 'Status atau tanggapan tidak valid.');
            }
            $pdo->beginTransaction();
            try {
                $pdo->prepare('UPDATE reports SET status = ? WHERE id = ?')->execute([$status, $id]);
                $pdo->prepare('INSERT INTO report_updates (report_id, admin_id, status_baru, catatan)
                               VALUES (?, ?, ?, ?)')->execute([$id, $p['id'], $status, $tanggapan]);
                $pdo->prepare('INSERT INTO notifications (user_id, report_id, pesan) VALUES (?, ?, ?)')
                    ->execute([$laporan['user_id'], $id,
                        sprintf('Laporan "%s" berstatus %s.', $laporan['judul'], $status)]);
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                throw $e;
            }
            keluarkan(petakanLaporan(ambilLaporan($pdo, $id)));
        }
                case 'laporan/hapus': {
            if ($metode !== 'POST') throw new Galat(405, 'Gunakan POST.');
            $p = penggunaSaatIni($pdo);
            $id = (int)($_GET['id'] ?? 0);
            $laporan = ambilLaporan($pdo, $id);
            // Hanya mahasiswa pemilik, dan hanya laporan yang masih menunggu.
            if ($p['peran'] !== 'mahasiswa'
                || $laporan['user_id'] !== $p['id']
                || $laporan['status'] !== 'menunggu') {
                throw new Galat(403, 'Tidak berhak.');
            }
            $st = $pdo->prepare('SELECT url FROM report_photos WHERE report_id = ?');
            $st->execute([$id]);
            $foto = $st->fetchAll(PDO::FETCH_COLUMN);
            $pdo->beginTransaction();
            try {
                foreach (['report_photos', 'report_updates', 'notifications'] as $tabel) {
                    $pdo->prepare("DELETE FROM $tabel WHERE report_id = ?")->execute([$id]);
                }
                $pdo->prepare('DELETE FROM reports WHERE id = ?')->execute([$id]);
                $pdo->commit();
            } catch (Throwable $e) {
                $pdo->rollBack();
                throw $e;
            }
            foreach ($foto as $url) {
                if (is_string($url) && !preg_match('#^https?://#', $url)) {
                    @unlink(__DIR__ . '/uploads/' . basename($url));
                }
            }
            keluarkan(['ok' => true]);
        }


        default:
            throw new Galat(404, 'Rute tidak ada.');
    }
} catch (Galat $e) {
    keluarkan(['pesan' => $e->getMessage()], $e->kode);
} catch (Throwable $e) {
    error_log('[laposi-api] ' . $e);
    keluarkan(['pesan' => 'Kesalahan server.'], 500);
}
