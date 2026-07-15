<?php
include 'dbconnect.php';
header("Content-Type: application/json");

$result = [];

// Check tables
$tables_query = $conn->query("SHOW TABLES");
$result['tables'] = [];
while ($row = $tables_query->fetch_array()) {
    $result['tables'][] = $row[0];
}

$tables_to_check = ['users', 'product_items', 'cart', 'orders', 'order_items', 'payments'];

foreach ($tables_to_check as $table) {
    if (in_array($table, $result['tables'])) {
        $columns = $conn->query("DESCRIBE $table");
        $result['structure'][$table] = [];
        while ($col = $columns->fetch_assoc()) {
            $result['structure'][$table][] = $col;
        }
    } else {
        $result['missing'][] = $table;
    }
}

echo json_encode($result, JSON_PRETTY_PRINT);
?>
