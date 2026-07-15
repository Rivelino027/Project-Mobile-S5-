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
$user_name = $userData['username'] ?? 'Customer';
$user_email = $userData['email'] ?? 'customer@example.com';

// Get cart items
$query = "SELECT c.id, c.quantity, p.id as product_id, p.name, p.price, p.promo, p.stock
          FROM cart c 
          JOIN product_items p ON c.product_id = p.id 
          WHERE c.user_id = ?";

$stmt = $conn->prepare($query);
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

$cart_items = [];
$invoice_items = [];
$total_amount = 0;

while ($row = $result->fetch_assoc()) {
    // Check stock availability
    if ($row['quantity'] > $row['stock']) {
        http_response_code(400);
        echo json_encode([
            "success" => false, 
            "message" => "Stok " . $row['name'] . " tidak mencukupi"
        ]);
        exit();
    }
    
    $price = (float) $row['price'];
    $promo = (float) $row['promo'];
    $effective_price = ($promo > 0 && $promo < $price) ? $promo : $price;
    $quantity = (int) $row['quantity'];
    
    $cart_items[] = [
        'product_id' => (int) $row['product_id'],
        'name' => $row['name'],
        'price' => $effective_price,
        'quantity' => $quantity
    ];
    
    // Format for Xendit invoice items
    $invoice_items[] = [
        'name' => $row['name'],
        'quantity' => $quantity,
        'price' => (int) $effective_price,
        'category' => 'Product'
    ];
    
    $total_amount += $effective_price * $quantity;
}

if (empty($cart_items)) {
    http_response_code(400);
    echo json_encode(["success" => false, "message" => "Keranjang kosong"]);
    exit();
}

// Generate unique order ID
$order_id = 'ORDER-' . time() . '-' . $user_id . '-' . substr(md5(uniqid()), 0, 6);

// Create Xendit Invoice
$xendit_response = Xendit::createInvoice(
    $order_id,
    (int) $total_amount,
    $user_email,
    "Pembayaran order " . $order_id,
    $invoice_items,
    [
        'given_names' => $user_name,
        'email' => $user_email
    ]
);

if (!$xendit_response['success']) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Gagal membuat invoice pembayaran",
        "error" => $xendit_response['data']['message'] ?? 'Unknown error'
    ]);
    exit();
}

$invoice_data = $xendit_response['data'];

// Start transaction
$conn->begin_transaction();

try {
    // Create order record
    $stmt = $conn->prepare("INSERT INTO orders (user_id, order_id, total_amount, status) VALUES (?, ?, ?, 'pending')");
    $stmt->bind_param("isd", $user_id, $order_id, $total_amount);
    $stmt->execute();
    $db_order_id = $conn->insert_id;
    
    // Create order items
    $stmt = $conn->prepare("INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)");
    foreach ($cart_items as $item) {
        $stmt->bind_param("iiid", $db_order_id, $item['product_id'], $item['quantity'], $item['price']);
        $stmt->execute();
    }
    
    // Create payment record
    $stmt = $conn->prepare("INSERT INTO payments (order_id, xendit_invoice_id, invoice_url, status) VALUES (?, ?, ?, 'PENDING')");
    $stmt->bind_param("iss", $db_order_id, $invoice_data['id'], $invoice_data['invoice_url']);
    $stmt->execute();
    
    // Update product stock
    $stmt = $conn->prepare("UPDATE product_items SET stock = stock - ? WHERE id = ?");
    foreach ($cart_items as $item) {
        $stmt->bind_param("ii", $item['quantity'], $item['product_id']);
        $stmt->execute();
    }
    
    // Clear cart
    $stmt = $conn->prepare("DELETE FROM cart WHERE user_id = ?");
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    
    $conn->commit();
    
    echo json_encode([
        "success" => true,
        "message" => "Order berhasil dibuat",
        "order_id" => $order_id,
        "total_amount" => $total_amount,
        "invoice_url" => $invoice_data['invoice_url'],
        "xendit_invoice_id" => $invoice_data['id'],
        "expiry_date" => $invoice_data['expiry_date'] ?? null
    ]);
    
} catch (Exception $e) {
    $conn->rollback();
    
    // Try to cancel the Xendit invoice
    if (isset($invoice_data['id'])) {
        Xendit::expireInvoice($invoice_data['id']);
    }
    
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Gagal memproses order",
        "error" => $e->getMessage()
    ]);
}
?>
