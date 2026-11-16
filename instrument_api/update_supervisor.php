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
require_once "db.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Only POST requests are allowed"
        )
    );

    exit();
}

$jsonData = file_get_contents("php://input");
$data = json_decode($jsonData, true);

if (!is_array($data)) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Invalid JSON data"
        )
    );

    exit();
}
$id = trim($data["id"] ?? "");
$title = trim($data["title"]?? "");
$fullName = trim($data["supervisor_name"] ?? "");
$department = trim($data["department_id"] ?? "");

if ($id === "" || $title === "" || $fullName === "" || $department === "") {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "title, supervisor name and department are required"
        )
    );

    $conn->close();
    exit();
}

$checkSql = "UPDATE supervisor SET title = ?, supervisor_name = ?, department_id = ? WHERE id = ?";

$statement = $conn->prepare($checkSql);

if ($statement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to update supervisor: " . $conn->error
        )
    );
    $conn->close();
    exit();
}

$statement->bind_param(
    "ssss",
    $title,
    $fullName,
    $department,
    $id
);

if ($statement->execute()) {
    echo json_encode([
        "success" => true,
        "message" => "Successfully updated",
        "id" => $id
    ]);
} else {
    http_response_code(500);

    echo json_encode([
            "success" => false,
            "message" => "Failed to update supervisor: " . $statement->error
    ]);
}

$statement->close();
$conn->close();

?>