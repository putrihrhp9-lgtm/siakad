<?php
include 'koneksi.php';

$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

$query = mysqli_query($koneksi, "SELECT * FROM users WHERE username='$username' AND password='$password'");
$data = mysqli_fetch_assoc($query);

if ($data) {
    echo json_encode([
        "success" => true,
        "role" => $data['role'],
        "nama" => $data['nama'],
        "id" => $data['id']
    ]);
} else {
    echo json_encode([
        "success" => false,
        "message" => "Username atau Password Salah"
    ]);
}
?>