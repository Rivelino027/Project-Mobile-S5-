<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
ini_set('log_errors', 1);
ini_set('error_log', 'php_error.log');

include 'dbconnect.php';
require_once 'jwt.php';
require_once 'xendit.php';

// CORS headers
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

// Handle preflight OPTIONS request
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Verify JWT token
$token = SimpleJWT::get_bearer_token();
$userData = null;

if ($token) {
    $userData = SimpleJWT::decode($token);
    
    // Check if token is expired
    if ($userData && isset($userData['exp']) && $userData['exp'] < time()) {
        $userData = null;
    }
}

if (!$userData) {
    http_response_code(401);
    echo json_encode(["success" => false, "message" => "Unauthorized"]);
    exit();
}

$user_id = $userData['id'];

$input = json_decode(file_get_contents("php://input"), true);
$action = $input['action'] ?? '';

if ($action == 'list') {
    // Get all orders for user
    $query = "SELECT o.id, o.order_id, o.total_amount, o.status, o.created_at,
                     p.invoice_url, p.xendit_invoice_id, p.status as payment_status, p.paid_at
              FROM orders o
              LEFT JOIN payments p ON o.id = p.order_id
              WHERE o.user_id = ?
              ORDER BY o.created_at DESC";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $orders = [];
    while ($row = $result->fetch_assoc()) {
        $orders[] = [
            'id' => $row['id'],
            'order_id' => $row['order_id'],
            'total_amount' => $row['total_amount'],
            'status' => $row['status'],
            'payment_status' => $row['payment_status'],
            'invoice_url' => $row['invoice_url'],
            'paid_at' => $row['paid_at'],
            'created_at' => $row['created_at']
        ];
    }
    
    echo json_encode([
        "success" => true,
        "orders" => $orders
    ]);

} elseif ($action == 'detail') {
    $order_id = $input['order_id'] ?? '';
    
    if (empty($order_id)) {
        echo json_encode(["success" => false, "message" => "Order ID required"]);
        exit();
    }
    
    // Get order details
    $query = "SELECT o.id, o.order_id, o.total_amount, o.status, o.created_at,
                     p.invoice_url, p.xendit_invoice_id, p.status as payment_status, p.paid_at
              FROM orders o
              LEFT JOIN payments p ON o.id = p.order_id
              WHERE o.order_id = ? AND o.user_id = ?";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("si", $order_id, $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        http_response_code(404);
        echo json_encode(["success" => false, "message" => "Order tidak ditemukan"]);
        exit();
    }
    
    $order = $result->fetch_assoc();
    $db_order_id = $order['id'];
    
    // Get order items
    $query = "SELECT oi.quantity, oi.price, p.name, p.images
              FROM order_items oi
              JOIN product_items p ON oi.product_id = p.id
              WHERE oi.order_id = ?";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $db_order_id);
    $stmt->execute();
    $items_result = $stmt->get_result();
    
    $items = [];
    while ($item = $items_result->fetch_assoc()) {
        $items[] = [
            'name' => $item['name'],
            'quantity' => $item['quantity'],
            'price' => $item['price'],
            'images' => $item['images'],
            'subtotal' => $item['price'] * $item['quantity']
        ];
    }
    
    echo json_encode([
        "success" => true,
        "order" => [
            'id' => $order['id'],
            'order_id' => $order['order_id'],
            'total_amount' => $order['total_amount'],
            'status' => $order['status'],
            'payment_status' => $order['payment_status'],
            'invoice_url' => $order['invoice_url'],
            'paid_at' => $order['paid_at'],
            'created_at' => $order['created_at'],
            'items' => $items
        ]
    ]);

} elseif ($action == 'status') {
    $order_id = $input['order_id'] ?? '';
    
    if (empty($order_id)) {
        echo json_encode(["success" => false, "message" => "Order ID required"]);
        exit();
    }
    
    // Get order with payment info
    $query = "SELECT o.status, p.xendit_invoice_id, p.status as payment_status
              FROM orders o
              LEFT JOIN payments p ON o.id = p.order_id
              WHERE o.order_id = ? AND o.user_id = ?";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("si", $order_id, $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 0) {
        http_response_code(404);
        echo json_encode(["success" => false, "message" => "Order tidak ditemukan"]);
        exit();
    }
    
    $order = $result->fetch_assoc();
    
    // Optionally check with Xendit for latest status
    if ($order['xendit_invoice_id'] && $order['status'] === 'pending') {
        $xendit_response = Xendit::getInvoice($order['xendit_invoice_id']);
        
        if ($xendit_response['success'] && isset($xendit_response['data']['status'])) {
            $order['payment_status'] = $xendit_response['data']['status'];
        }
    }
    
    echo json_encode([
        "success" => true,
        "order_id" => $order_id,
        "status" => $order['status'],
        "payment_status" => $order['payment_status']
    ]);

} else {
    echo json_encode(["success" => false, "message" => "Aksi tidak valid"]);
}
?>
