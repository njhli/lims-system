<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(200);
    exit();
}
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . "/db.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Only POST requests are allowed"
    ]);
    exit();
}

$data = json_decode(file_get_contents("php://input"), true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON data"
    ]);
    $conn->close();
    exit();
}

$username = trim($data["username"] ?? "");
$password = $data["password"] ?? "";

if ($username === "" || strlen($username) > 50 || strlen($password) < 5) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Username is required (maximum 50 characters) and password must be at least 5 characters"
    ]);
    $conn->close();
    exit();
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);

$sql = "INSERT INTO users (username, password_hash) VALUES (?, ?)";
$statement = $conn->prepare($sql);

if ($statement === false) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Unable to prepare registration"
    ]);
    $conn->close();
    exit();
}

$statement->bind_param("ss", $username, $passwordHash);

if ($statement->execute()) {
    http_response_code(201);
    echo json_encode([
        "success" => true,
        "message" => "Account registered successfully"
    ]);
} elseif ($statement->errno === 1062) {
    http_response_code(409);
    echo json_encode([
        "success" => false,
        "message" => "Username already exists"
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Unable to register account"
    ]);
}

$statement->close();
$conn->close();