<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);
ini_set('log_errors', 1);
ini_set('error_log', 'php_error.log');

include_once 'dbconnect.php';
$stat  = $conn->prepare("SELECT id, name, price, promo, description, images, stock, vendors, category FROM product_items where category = 'Sepatu Wanita';");
$stat->execute();
$stat->bind_result($id, $name, $price, $promo, $description, $images, $stock, $vendors, $category);

$arrayproduct = array();
while($stat->fetch()){
    $data = array();
    $data['id'] = $id;
    $data['name'] = $name;
    $data['price'] = $price;
    $data['promo'] = $promo;
    $data['description'] = $description;
    $data['images'] = $images;
    $data['stock'] = $stock;
    $data['vendors'] = $vendors;
    $data['category'] = $category;
    array_push($arrayproduct, $data);
}

echo json_encode($arrayproduct);

?>