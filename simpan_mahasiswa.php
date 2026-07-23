<?php
include "koneksi.php";

$nim = $_POST['nim'] ?? '';
$nama = $_POST['nama'] ?? '';
$jurusan = $_POST['jurusan'] ?? '';
$alamat = $_POST['alamat'] ?? '';

if (empty($nim) || empty($nama) || empty($jurusan) || empty($alamat)) {
    echo json_encode([
        "success" => false,
        "message" => "Data tidak boleh kosong"
    ]);
    exit;
}

$query = mysqli_query($koneksi, "INSERT INTO mahasiswa (nim, nama, jurusan, alamat) VALUES ('$nim', '$nama', '$jurusan', '$alamat')");

if ($query) {
    echo json_encode([
        "success" => true
    ]);
} else {
    echo json_encode([
        "success" => false
    ]);
}
?>