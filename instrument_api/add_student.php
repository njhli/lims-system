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

$fullName = trim($data["full_name"] ?? "");
$department = trim($data["department_id"] ?? "");
$emailAddress = trim($data["email_address"] ?? "");
$supervisor = trim($data["supervisor_id"] ?? "");

if ($fullName === "" || $emailAddress === "") {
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

$checkSql = "SELECT id FROM student WHERE email_address = ?";

$checkStatement = $conn->prepare($checkSql);

if ($checkStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to check email address"
        )
    );

    $conn->close();
    exit();
}

$checkStatement->bind_param(
    "s",
    $emailAddress
);

$checkStatement->execute();
$checkStatement->store_result();

if ($checkStatement->num_rows > 0) {
    http_response_code(409);

    echo json_encode(
        array(
            "success" => false,
            "message" => "This email address is already registered"
        )
    );

    $checkStatement->close();
    $conn->close();
    exit();
}

$checkStatement->close();

$sql = "INSERT INTO student (
            full_name,
            department_id,
            email_address,
            supervisor_id
        ) VALUES (?, ?, ?, ?)";

$statement = $conn->prepare($sql);

if ($statement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "SQL preparation failed: " . $conn->error
        )
    );

    $conn->close();
    exit();
}

$statement->bind_param(
    "ssss",
    $fullName,
    $department,
    $emailAddress,
    $supervisor
);

if ($statement->execute()) {
    http_response_code(200);

    echo json_encode(
        array(
            "success" => true,
            "message" => "Student successfully added",
            "id" => $conn->insert_id
        )
    );
} else {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to save student: " . $statement->error
        )
    );
}

$statement->close();
$conn->close();

?>