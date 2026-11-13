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
$fullName = trim($data["full_name"] ?? "");
$department = trim($data["department_id"] ?? "");
$emailAddress = trim($data["email_address"] ?? "");
$supervisor = trim($data["supervisor_id"] ?? "");

if ($id === "" || $fullName === "" || $emailAddress === "" || $department === "" || $supervisor === "") {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Full name and email address are required"
        )
    );

    exit();
}

if (!filter_var($emailAddress, FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Please enter a valid email address"
        )
    );

    exit();
}

$checkSql = "UPDATE student SET full_name = ?, department_id = ?, email_address = ?, supervisor_id = ? WHERE id = ?";

$checkStatement = $conn->prepare($checkSql);

if ($checkStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to update student: " . $conn->error
        )
    );

    $conn->close();
    exit();
}

$checkStatement->bind_param(
    "sssss",
    $fullName,
    $department,
    $emailAddress,
    $supervisor,
    $id
);

if ($checkStatement->execute()) {
    echo json_encode([
        "success" => true,
        "message" => "Successfully updated",
        "id" => $id
    ]);
} else {
    http_response_code(500);

    echo json_encode([
            "success" => false,
            "message" => "Failed to update student: " . $checkStatement->error
    ]);
}

$checkStatement->close();
$conn->close();

?>