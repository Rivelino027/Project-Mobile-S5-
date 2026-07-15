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

$input = json_decode(file_get_contents("php://input"), true);
$action = $input['action'] ?? '';

if ($action == 'register') {
    $username = $input['username'] ?? '';
    $email = $input['email'] ?? '';
    $password = $input['password'] ?? '';

    // Validation
    if (empty($username) || empty($email) || empty($password)) {
        echo json_encode(["success" => false, "message" => "Semua field wajib diisi"]);
        exit();
    }

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        echo json_encode(["success" => false, "message" => "Format email tidak valid"]);
        exit();
    }

    if (strlen($password) < 6) {
        echo json_encode(["success" => false, "message" => "Password minimal 6 karakter"]);
        exit();
    }

    $hashedPassword = password_hash($password, PASSWORD_DEFAULT);

    $check = $conn->prepare("SELECT id FROM users WHERE email = ?");
    $check->bind_param("s", $email);
    $check->execute();
    if ($check->get_result()->num_rows > 0) {
        echo json_encode(["success" => false, "message" => "Email sudah terdaftar"]);
    } else {
        $stmt = $conn->prepare("INSERT INTO users (username, email, password) VALUES (?, ?, ?)");
        $stmt->bind_param("sss", $username, $email, $hashedPassword);
        if ($stmt->execute()) {
            $userId = $conn->insert_id;
            $payload = [
                'id' => $userId,
                'username' => $username,
                'email' => $email,
                'exp' => time() + (60 * 60 * 24 * 7) // 7 days
            ];
            $token = SimpleJWT::encode($payload);
            
            echo json_encode([
                "success" => true, 
                "message" => "Register Berhasil",
                "token" => $token,
                "user" => [
                    "id" => $userId,
                    "username" => $username,
                    "email" => $email
                ]
            ]);
        } else {
            echo json_encode(["success" => false, "message" => "Gagal Register"]);
        }
    }

} elseif ($action == 'login') {
    $email = $input['email'] ?? '';
    $password = $input['password'] ?? '';

    if (empty($email) || empty($password)) {
        echo json_encode(["success" => false, "message" => "Email dan password wajib diisi"]);
        exit();
    }

    $stmt = $conn->prepare("SELECT id, username, email, password FROM users WHERE email = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($row = $result->fetch_assoc()) {
        if (password_verify($password, $row['password'])) {
            $payload = [
                'id' => $row['id'],
                'username' => $row['username'],
                'email' => $row['email'],
                'exp' => time() + (60 * 60 * 24 * 7) // 7 days
            ];
            $token = SimpleJWT::encode($payload);

            echo json_encode([
                "success" => true, 
                "message" => "Login Berhasil",
                "token" => $token,
                "user" => [
                    "id" => $row['id'],
                    "username" => $row['username'],
                    "email" => $row['email']
                ]
            ]);
        } else {
            echo json_encode(["success" => false, "message" => "Password Salah"]);
        }
    } else {
        echo json_encode(["success" => false, "message" => "Email tidak ditemukan"]);
    }

} elseif ($action == 'profile') {
    // Get user profile from token
    $token = SimpleJWT::get_bearer_token();
    
    if (!$token) {
        http_response_code(401);
        echo json_encode(["success" => false, "message" => "Token tidak ditemukan"]);
        exit();
    }

    $userData = SimpleJWT::decode($token);
    
    if (!$userData) {
        http_response_code(401);
        echo json_encode(["success" => false, "message" => "Token tidak valid"]);
        exit();
    }

    // Check if token is expired
    if (isset($userData['exp']) && $userData['exp'] < time()) {
        http_response_code(401);
        echo json_encode(["success" => false, "message" => "Token sudah kadaluarsa"]);
        exit();
    }

    // Fetch fresh user data from database
    $stmt = $conn->prepare("SELECT id, username, email, created_at FROM users WHERE id = ?");
    $stmt->bind_param("i", $userData['id']);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($row = $result->fetch_assoc()) {
        echo json_encode([
            "success" => true,
            "user" => [
                "id" => $row['id'],
                "username" => $row['username'],
                "email" => $row['email'],
                "created_at" => $row['created_at']
            ]
        ]);
    } else {
        http_response_code(404);
        echo json_encode(["success" => false, "message" => "User tidak ditemukan"]);
    }

} elseif ($action == 'refresh') {
    // Refresh token
    $token = SimpleJWT::get_bearer_token();
    
    if (!$token) {
        http_response_code(401);
        echo json_encode(["success" => false, "message" => "Token tidak ditemukan"]);
        exit();
    }

    $userData = SimpleJWT::decode($token);
    
    if (!$userData) {
        http_response_code(401);
        echo json_encode(["success" => false, "message" => "Token tidak valid"]);
        exit();
    }

    // Generate new token
    $payload = [
        'id' => $userData['id'],
        'username' => $userData['username'],
        'email' => $userData['email'],
        'exp' => time() + (60 * 60 * 24 * 7) // 7 days
    ];
    $newToken = SimpleJWT::encode($payload);

    echo json_encode([
        "success" => true,
        "message" => "Token refreshed",
        "token" => $newToken
    ]);

} else {
    echo json_encode(["success" => false, "message" => "Aksi tidak valid"]);
}
?>
