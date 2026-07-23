<?php
include "koneksi.php";

$action = $_REQUEST['action'] ?? '';

// 1. Ambil Semua Mata Kuliah
if ($action == 'get_mk') {
    $query = mysqli_query($koneksi, "SELECT * FROM mata_kuliah");
    $data = [];
    while ($row = mysqli_fetch_assoc($query)) {
        $data[] = $row;
    }
    echo json_encode(["success" => true, "data" => $data]);
} 

// 2. Ajukan KRS (Oleh Mahasiswa)
else if ($action == 'ajukan_krs') {
    $id_mahasiswa = $_POST['id_mahasiswa'] ?? '';
    $id_mk = $_POST['id_mk'] ?? '';

    $cek = mysqli_query($koneksi, "SELECT * FROM krs WHERE id_mahasiswa='$id_mahasiswa' AND id_mk='$id_mk'");
    if (mysqli_num_rows($cek) > 0) {
        echo json_encode(["success" => false, "message" => "Mata kuliah sudah pernah diajukan"]);
    } else {
        $query = mysqli_query($koneksi, "INSERT INTO krs (id_mahasiswa, id_mk, status) VALUES ('$id_mahasiswa', '$id_mk', 'Pending')");
        if ($query) {
            echo json_encode(["success" => true, "message" => "KRS Berhasil Diajukan"]);
        } else {
            echo json_encode(["success" => false, "message" => "Gagal Mengajukan KRS"]);
        }
    }
}

// 3. Lihat KHS / Nilai (Untuk Mahasiswa)
else if ($action == 'get_khs') {
    $id_mahasiswa = $_POST['id_mahasiswa'] ?? '';
    $query = mysqli_query($koneksi, "SELECT mk.kode_mk, mk.nama_mk, mk.sks, krs.status, n.nilai_tugas, n.nilai_uts, n.nilai_uas, n.nilai_akhir 
                                    FROM krs 
                                    JOIN mata_kuliah mk ON krs.id_mk = mk.id 
                                    LEFT JOIN nilai n ON krs.id = n.id_krs 
                                    WHERE krs.id_mahasiswa = '$id_mahasiswa'");
    $data = [];
    while ($row = mysqli_fetch_assoc($query)) {
        $data[] = $row;
    }
    echo json_encode(["success" => true, "data" => $data]);
}

// 4. DITAMBAHKAN DI SINI: Ambil Daftar KRS untuk Admin (Persetujuan KRS)
else if ($action == 'get_krs_admin') {
    $query = mysqli_query($koneksi, "SELECT krs.id, u.nama AS nama_mahasiswa, mk.kode_mk, mk.nama_mk, krs.status 
                                    FROM krs 
                                    JOIN users u ON krs.id_mahasiswa = u.id 
                                    JOIN mata_kuliah mk ON krs.id_mk = mk.id 
                                    ORDER BY krs.id DESC");
    $data = [];
    while ($row = mysqli_fetch_assoc($query)) {
        $data[] = $row;
    }
    echo json_encode(["success" => true, "data" => $data]);
}

// 5. DITAMBAHKAN DI SINI: Update Status Persetujuan KRS oleh Admin
else if ($action == 'approve_krs') {
    $id_krs = $_POST['id_krs'] ?? '';
    $status = $_POST['status'] ?? 'Disetujui'; // Disetujui / Ditolak

    $query = mysqli_query($koneksi, "UPDATE krs SET status='$status' WHERE id='$id_krs'");
    if ($query) {
        echo json_encode(["success" => true, "message" => "Status KRS berhasil diperbarui"]);
    } else {
        echo json_encode(["success" => false, "message" => "Gagal memperbarui status KRS"]);
    }
}
?>