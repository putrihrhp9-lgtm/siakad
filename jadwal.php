<?php
include "koneksi.php";

$action = $_REQUEST['action'] ?? '';

// 1. Ambil Semua Jadwal Kuliah (Untuk Mahasiswa & Dosen)
if ($action == 'get_jadwal') {
    $query = mysqli_query($koneksi, "SELECT j.id, mk.kode_mk, mk.nama_mk, d.nama AS nama_dosen, j.hari, j.jam, j.ruang 
                                    FROM jadwal j 
                                    JOIN mata_kuliah mk ON j.id_mk = mk.id 
                                    LEFT JOIN dosen d ON mk.id_dosen = d.id 
                                    ORDER BY FIELD(j.hari, 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu')");
    $data = [];
    while ($row = mysqli_fetch_assoc($query)) {
        $data[] = $row;
    }
    echo json_encode(["success" => true, "data" => $data]);
} 

// 2. Tambah / Atur Jadwal (Oleh Admin)
else if ($action == 'simpan_jadwal') {
    $id_mk = $_POST['id_mk'] ?? '';
    $hari = $_POST['hari'] ?? '';
    $jam = $_POST['jam'] ?? '';
    $ruang = $_POST['ruang'] ?? '';

    if (empty($id_mk) || empty($hari) || empty($jam) || empty($ruang)) {
        echo json_encode(["success" => false, "message" => "Semua field wajib diisi"]);
        exit;
    }

    $query = mysqli_query($koneksi, "INSERT INTO jadwal (id_mk, hari, jam, ruang) VALUES ('$id_mk', '$hari', '$jam', '$ruang')");
    if ($query) {
        echo json_encode(["success" => true, "message" => "Jadwal berhasil ditambahkan"]);
    } else {
        echo json_encode(["success" => false, "message" => "Gagal menambahkan jadwal"]);
    }
}
?>