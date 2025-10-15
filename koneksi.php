<?php
$host = "localhost";
$user = "root";
$pass = "";
$db   = "db_toko"; // Ganti sesuai nama database kamu

$koneksi = new mysqli($host, $user, $pass, $db);

// Cek koneksi
if ($koneksi->connect_error) {
    die("Koneksi gagal: " . $koneksi->connect_error);
}
?>
