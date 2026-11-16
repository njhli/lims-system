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
$studentId = isset($data["student_id"])
    ? intval($data["student_id"])
    : 0;

$id = isset($data["booking_id"])?intval($data["booking_id"]):0;

$instrumentId = isset($data["instrument_id"])
    ? intval($data["instrument_id"])
    : 0;

$usageDate = isset($data["usage_date"])
    ? trim($data["usage_date"])
    : "";

$StartTime =
    isset($data["start_time"])
        ? trim($data["start_time"])
        : "";

$EndTime =
    isset($data["end_time"])
        ? trim($data["end_time"])
        : "";

if ($studentId === 0 || $instrumentId === 0 || $usageDate === "" || $StartTime === "" || $EndTime === "") {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "All fields are required"
        )
    );

    exit();
}

$checkSql = "UPDATE instrument_usage SET student_id = ?, instrument_id = ?, usage_date = ?, start_time = ?, end_time = ? WHERE id = ?";

$checkStatement = $conn->prepare($checkSql);

if ($checkStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to update booking: " . $conn->error
        )
    );

    $conn->close();
    exit();
}

$checkStatement->bind_param(
    "iisssi",
    $studentId,
    $instrumentId,
    $usageDate,
    $StartTime,
    $EndTime,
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
            "message" => "Failed to update booking: " . $checkStatement->error
    ]);
}

$checkStatement->close();
$conn->close();

?>