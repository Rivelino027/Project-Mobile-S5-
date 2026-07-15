<?php
// Payment Success Page
header("Content-Type: application/json");

$order_id = $_GET['order_id'] ?? '';

echo json_encode([
    "success" => true,
    "message" => "Pembayaran berhasil!",
    "order_id" => $order_id
]);
?>
