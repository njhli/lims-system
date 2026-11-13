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
    echo json_encode(array(
        "success" => false,
        "message" => "Only POST requests are allowed"
    ));
    exit();
}

$jsonData = file_get_contents("php://input");
$data = json_decode($jsonData, true);

if (!is_array($data)) {
    http_response_code(400);
    echo json_encode(array(
        "success" => false,
        "message" => "Invalid JSON data"
    ));
    $conn->close();
    exit();
}

$bookingId = isset($data["booking_id"])
    ? intval($data["booking_id"])
    : 0;

if ($bookingId <= 0) {
    http_response_code(400);
    echo json_encode(array(
        "success" => false,
        "message" => "A valid booking ID is required"
    ));
    $conn->close();
    exit();
}

$sql = "DELETE FROM instrument_usage WHERE id = ?";
$statement = $conn->prepare($sql);

if ($statement === false) {
    http_response_code(500);
    echo json_encode(array(
        "success" => false,
        "message" => "Unable to prepare delete request"
    ));
    $conn->close();
    exit();
}

$statement->bind_param("i", $bookingId);

if (!$statement->execute()) {
    http_response_code(500);
    echo json_encode(array(
        "success" => false,
        "message" => "Failed to delete booking"
    ));
    $statement->close();
    $conn->close();
    exit();
}

if ($statement->affected_rows === 0) {
    http_response_code(404);
    echo json_encode(array(
        "success" => false,
        "message" => "Booking not found"
    ));
} else {
    http_response_code(200);
    echo json_encode(array(
        "success" => true,
        "message" => "Booking successfully deleted"
    ));
}

$statement->close();
$conn->close();

?>