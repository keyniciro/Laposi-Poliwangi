<?php
// Salin file ini menjadi config.php, lalu isi sandi database ServBay.
// config.php TIDAK boleh di-commit (sudah ada di .gitignore).
return [
    'db_host' => '127.0.0.1',
    'db_port' => 3306,
    'db_name' => 'laposi_poliwangi',
    'db_user' => 'root',
    'db_pass' => 'ISI_SANDI_ROOT_SERVBAY',
    'zona_waktu' => 'Asia/Jakarta',
    'masa_token_hari' => 7,
    'maks_foto_byte' => 4 * 1024 * 1024,
];
