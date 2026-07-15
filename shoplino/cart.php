<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
ini_set('log_errors', 1);
ini_set('error_log', 'php_error.log');

include 'dbconnect.php';
require_once 'jwt.php';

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

if ($action == 'view') {
    $query = "SELECT c.id, c.quantity, c.product_id, p.name, p.price, p.promo, p.images, p.stock
              FROM cart c 
              JOIN product_items p ON c.product_id = p.id 
              WHERE c.user_id = ?";
    
    $stmt = $conn->prepare($query);
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    
    $cart_items = [];
    $subtotal = 0;
    $total_items = 0;
    
    while ($row = $result->fetch_assoc()) {
        $effective_price = ($row['promo'] > 0 && $row['promo'] < $row['price']) ? $row['promo'] : $row['price'];
        $item_total = $effective_price * $row['quantity'];
        $subtotal += $item_total;
        $total_items += $row['quantity'];
        
        $cart_items[] = [
            'id' => $row['id'],
            'product_id' => $row['product_id'],
            'name' => $row['name'],
            'price' => $row['price'],
            'promo' => $row['promo'],
            'effective_price' => $effective_price,
            'images' => $row['images'],
            'quantity' => $row['quantity'],
            'stock' => $row['stock'],
            'item_total' => $item_total
        ];
    }
    
    echo json_encode([
        "success" => true,
        "items" => $cart_items,
        "summary" => [
            "total_items" => $total_items,
            "subtotal" => $subtotal
        ]
    ]);

} elseif ($action == 'add') {
    $product_id = $input['product_id'] ?? 0;
    $quantity = $input['quantity'] ?? 1;

    if ($product_id <= 0) {
        echo json_encode(["success" => false, "message" => "Product ID tidak valid"]);
        exit();
    }

    // Check if product exists and has stock
    $checkProduct = $conn->prepare("SELECT id, stock FROM product_items WHERE id = ?");
    $checkProduct->bind_param("i", $product_id);
    $checkProduct->execute();
    $productResult = $checkProduct->get_result();
    
    if ($productResult->num_rows == 0) {
        echo json_encode(["success" => false, "message" => "Produk tidak ditemukan"]);
        exit();
    }
    
    $product = $productResult->fetch_assoc();
    if ($product['stock'] < $quantity) {
        echo json_encode(["success" => false, "message" => "Stok tidak mencukupi"]);
        exit();
    }

    // Check if product already in cart
    $check = $conn->prepare("SELECT id, quantity FROM cart WHERE user_id = ? AND product_id = ?");
    $check->bind_param("ii", $user_id, $product_id);
    $check->execute();
    $cartResult = $check->get_result();
    
    if ($cartResult->num_rows > 0) {
        $cartItem = $cartResult->fetch_assoc();
        $newQty = $cartItem['quantity'] + $quantity;
        
        if ($newQty > $product['stock']) {
            echo json_encode(["success" => false, "message" => "Melebihi stok tersedia"]);
            exit();
        }
        
        $update = $conn->prepare("UPDATE cart SET quantity = ? WHERE id = ?");
        $update->bind_param("ii", $newQty, $cartItem['id']);
        $exec = $update->execute();
    } else {
        $insert = $conn->prepare("INSERT INTO cart (user_id, product_id, quantity) VALUES (?, ?, ?)");
        $insert->bind_param("iii", $user_id, $product_id, $quantity);
        $exec = $insert->execute();
    }

    if ($exec) {
        echo json_encode(["success" => true, "message" => "Berhasil ditambahkan ke keranjang"]);
    } else {
        echo json_encode(["success" => false, "message" => "Gagal menambahkan ke keranjang"]);
    }

} elseif ($action == 'update') {
    $cart_id = $input['cart_id'] ?? 0;
    $quantity = $input['quantity'] ?? 1;

    if ($cart_id <= 0 || $quantity <= 0) {
        echo json_encode(["success" => false, "message" => "Data tidak valid"]);
        exit();
    }

    // Verify cart belongs to user and check stock
    $check = $conn->prepare("SELECT c.id, c.product_id, p.stock FROM cart c 
                             JOIN product_items p ON c.product_id = p.id 
                             WHERE c.id = ? AND c.user_id = ?");
    $check->bind_param("ii", $cart_id, $user_id);
    $check->execute();
    $result = $check->get_result();

    if ($result->num_rows == 0) {
        echo json_encode(["success" => false, "message" => "Item tidak ditemukan"]);
        exit();
    }

    $item = $result->fetch_assoc();
    if ($quantity > $item['stock']) {
        echo json_encode(["success" => false, "message" => "Melebihi stok tersedia"]);
        exit();
    }

    $stmt = $conn->prepare("UPDATE cart SET quantity = ? WHERE id = ? AND user_id = ?");
    $stmt->bind_param("iii", $quantity, $cart_id, $user_id);
    
    if ($stmt->execute()) {
        echo json_encode(["success" => true, "message" => "Keranjang diperbarui"]);
    } else {
        echo json_encode(["success" => false, "message" => "Gagal memperbarui"]);
    }

} elseif ($action == 'delete') {
    $cart_id = $input['cart_id'] ?? 0;

    if ($cart_id <= 0) {
        echo json_encode(["success" => false, "message" => "Cart ID tidak valid"]);
        exit();
    }

    $stmt = $conn->prepare("DELETE FROM cart WHERE id = ? AND user_id = ?");
    $stmt->bind_param("ii", $cart_id, $user_id);
    
    if ($stmt->execute() && $stmt->affected_rows > 0) {
        echo json_encode(["success" => true, "message" => "Item dihapus dari keranjang"]);
    } else {
        echo json_encode(["success" => false, "message" => "Item tidak ditemukan"]);
    }

} elseif ($action == 'clear') {
    $stmt = $conn->prepare("DELETE FROM cart WHERE user_id = ?");
    $stmt->bind_param("i", $user_id);
    
    if ($stmt->execute()) {
        echo json_encode(["success" => true, "message" => "Keranjang dikosongkan"]);
    } else {
        echo json_encode(["success" => false, "message" => "Gagal mengosongkan keranjang"]);
    }

} elseif ($action == 'count') {
    $stmt = $conn->prepare("SELECT COALESCE(SUM(quantity), 0) as total FROM cart WHERE user_id = ?");
    $stmt->bind_param("i", $user_id);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    
    echo json_encode([
        "success" => true,
        "count" => (int)$row['total']
    ]);

} else {
    echo json_encode(["success" => false, "message" => "Aksi tidak valid"]);
}
?>