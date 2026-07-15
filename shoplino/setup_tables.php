<?php
include 'dbconnect.php';

$queries = [
    "CREATE TABLE IF NOT EXISTS order_items (
        id INT AUTO_INCREMENT PRIMARY KEY,
        order_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL,
        price DOUBLE NOT NULL
    ) ENGINE=InnoDB;",
    
    "CREATE TABLE IF NOT EXISTS payments (
        id INT AUTO_INCREMENT PRIMARY KEY,
        order_id INT NOT NULL,
        xendit_invoice_id VARCHAR(255) NOT NULL,
        invoice_url TEXT NOT NULL,
        status VARCHAR(50) NOT NULL,
        paid_at TIMESTAMP NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    ) ENGINE=InnoDB;"
];

foreach ($queries as $sql) {
    if ($conn->query($sql)) {
        echo "Successfully executed: " . substr($sql, 0, 50) . "...\n";
    } else {
        echo "Error executing query: " . $conn->error . "\n";
    }
}
?>
