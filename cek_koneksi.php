<?php
include "koneksi.php";

if ($koneksi) {
    echo json_encode([
        "status" => true,
        "message" => "API Connected"
    ]);
} else {
    echo json_encode([
        "status" => false,
        "message" => "API Disconnected"
    ]);
}
?>