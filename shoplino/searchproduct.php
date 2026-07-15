<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
ini_set('log_errors', 1);
ini_set('error_log', 'php_error.log');

include_once 'dbconnect.php';
$search = $_GET['search'];

$sql = "SELECT * FROM product_items WHERE name LIKE '%$search%'
|| vendors LIKE '%$search%'
|| category LIKE '%$search%';";
$exec = mysqli_query($conn, $sql);
$exec = $conn->query($sql);
$itemproduct = array();
if($exec->num_rows > 0){
while ($row = $exec->fetch_assoc()){
    $itemproduct[] = $row;
    }
}

echo json_encode($itemproduct);
$conn->close();

?>