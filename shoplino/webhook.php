<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
ini_set('log_errors', 1);
ini_set('error_log', 'php_error.log');

include 'dbconnect.php';
require_once 'xendit.php';

// CORS headers
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, X-CALLBACK-TOKEN");

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method not allowed"]);
    exit();
}

// Get callback token from header
$callback_token = $_SERVER['HTTP_X_CALLBACK_TOKEN'] ?? '';

// Verify webhook token
if (!Xendit::verifyWebhookToken($callback_token)) {
    http_response_code(401);
    echo json_encode(["success" => false, "message" => "Invalid callback token"]);
    exit();
}

// Get webhook payload
$payload = json_decode(file_get_contents("php://input"), true);

if (!$payload) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Invalid payload"]);
    exit();
}

// Log webhook for debugging
$log_file = '/tmp/xendit_webhook_' . date('Y-m-d') . '.log';
file_put_contents($log_file, date('Y-m-d H:i:s') . " - " . json_encode($payload) . "\n", FILE_APPEND);

// Get invoice data
$external_id = $payload['external_id'] ?? '';
$xendit_invoice_id = $payload['id'] ?? '';
$status = $payload['status'] ?? '';
$paid_at = $payload['paid_at'] ?? null;

if (empty($external_id) || empty($status)) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Missing required fields"]);
    exit();
}

// Find order by order_id (external_id)
$stmt = $conn->prepare("SELECT o.id, o.status FROM orders o WHERE o.order_id = ?");
$stmt->bind_param("s", $external_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 0) {
    http_response_code(404);
    echo json_encode(["success" => false, "message" => "Order not found"]);
    exit();
}

$order = $result->fetch_assoc();
$order_db_id = $order['id'];

// Map Xendit status to our status
$order_status = 'pending';
switch ($status) {
    case 'PAID':
    case 'SETTLED':
        $order_status = 'paid';
        break;
    case 'EXPIRED':
        $order_status = 'expired';
        break;
    case 'FAILED':
        $order_status = 'failed';
        break;
}

// Start transaction
$conn->begin_transaction();

try {
    // Update order status
    $stmt = $conn->prepare("UPDATE orders SET status = ? WHERE id = ?");
    $stmt->bind_param("si", $order_status, $order_db_id);
    $stmt->execute();
    
    // Update payment status
    if ($paid_at) {
        $stmt = $conn->prepare("UPDATE payments SET status = ?, paid_at = ? WHERE order_id = ?");
        $stmt->bind_param("ssi", $status, $paid_at, $order_db_id);
    } else {
        $stmt = $conn->prepare("UPDATE payments SET status = ? WHERE order_id = ?");
        $stmt->bind_param("si", $status, $order_db_id);
    }
    $stmt->execute();
    
    // If payment failed or expired, restore stock
    if ($order_status === 'failed' || $order_status === 'expired') {
        // Get order items
        $stmt = $conn->prepare("SELECT product_id, quantity FROM order_items WHERE order_id = ?");
        $stmt->bind_param("i", $order_db_id);
        $stmt->execute();
        $items_result = $stmt->get_result();
        
        // Restore stock
        $restore_stmt = $conn->prepare("UPDATE product_items SET stock = stock + ? WHERE id = ?");
        while ($item = $items_result->fetch_assoc()) {
            $restore_stmt->bind_param("ii", $item['quantity'], $item['product_id']);
            $restore_stmt->execute();
        }
    }
    
    $conn->commit();
    
    echo json_encode([
        "success" => true,
        "message" => "Webhook processed successfully",
        "order_id" => $external_id,
        "status" => $order_status
    ]);
    
} catch (Exception $e) {
    $conn->rollback();
    
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to process webhook",
        "error" => $e->getMessage()
    ]);
}
?>
