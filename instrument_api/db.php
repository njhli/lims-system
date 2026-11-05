<?php

header("Content-Type: application/json; charset=UTF-8");
date_default_timezone_set("Asia/Kuala_Lumpur");

$host = "localhost";
$username = "root";
$password = "";
$database = "instrument_management";

$conn = new mysqli(
    $host,
    $username,
    $password,
    $database
);

if ($conn->connect_error) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Database connection failed: " . $conn->connect_error
        )
    );

    exit();
}

$conn->set_charset("utf8mb4");
$conn->query("SET time_zone = '+08:00'");

?>