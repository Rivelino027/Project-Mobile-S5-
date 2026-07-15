<?php
// Payment Failed Page
header("Content-Type: application/json");

$order_id = $_GET['order_id'] ?? '';

echo json_encode([
    "success" => false,
    "message" => "Pembayaran gagal atau dibatalkan",
    "order_id" => $order_id
]);
?>
