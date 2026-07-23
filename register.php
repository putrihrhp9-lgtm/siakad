<?php
include "koneksi.php";

$nama = $_POST['nama'] ?? '';
$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

if (empty($nama) || empty($username) || empty($password)) {
    echo json_encode([
        "success" => false,
        "message" => "Data tidak boleh kosong"
    ]);
    exit;
}

$query = mysqli_query($koneksi, "INSERT INTO users (nama, username, password) VALUES ('$nama', '$username', '$password')");

if ($query) {
    echo json_encode([
        "success" => true
    ]);
} else {
    echo json_encode([
        "success" => false,
        "message" => "Gagal mendaftar"
    ]);
}
?>