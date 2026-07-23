<?php
include "koneksi.php";

$id_krs = $_POST['id_krs'] ?? '';
$nilai_tugas = $_POST['nilai_tugas'] ?? 0;
$nilai_uts = $_POST['nilai_uts'] ?? 0;
$nilai_uas = $_POST['nilai_uas'] ?? 0;

if (empty($id_krs)) {
    echo json_encode(["success" => false, "message" => "ID KRS tidak boleh kosong"]);
    exit;
}

// Hitung Nilai Akhir (Contoh Bobot: 20% Tugas + 30% UTS + 50% UAS)
$nilai_akhir = ($nilai_tugas * 0.2) + ($nilai_uts * 0.3) + ($nilai_uas * 0.5);

// Cek apakah nilai sudah ada
$cek = mysqli_query($koneksi, "SELECT * FROM nilai WHERE id_krs='$id_krs'");

if (mysqli_num_rows($cek) > 0) {
    $query = mysqli_query($koneksi, "UPDATE nilai SET nilai_tugas='$nilai_tugas', nilai_uts='$nilai_uts', nilai_uas='$nilai_uas', nilai_akhir='$nilai_akhir' WHERE id_krs='$id_krs'");
} else {
    $query = mysqli_query($koneksi, "INSERT INTO nilai (id_krs, nilai_tugas, nilai_uts, nilai_uas, nilai_akhir) VALUES ('$id_krs', '$nilai_tugas', '$nilai_uts', '$nilai_uas', '$nilai_akhir')");
}

if ($query) {
    echo json_encode(["success" => true, "message" => "Nilai berhasil disimpan", "nilai_akhir" => $nilai_akhir]);
} else {
    echo json_encode(["success" => false, "message" => "Gagal menyimpan nilai"]);
}
?>