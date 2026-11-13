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
$acronym = isset($data["acronym"])
    ? trim($data["acronym"])
    : "";

$instrumentName = isset($data["instrument_name"])
    ? trim($data["instrument_name"])
    : "";

$model = isset($data["model"])
    ? trim($data["model"])
    : "";

$manufacturer = isset($data["manufacturer"])
    ? trim($data["manufacturer"])
    : "";

$serviceContract = isset($data["svc_contract"])
    ? trim($data["svc_contract"])
    : "";

$pmDate = isset($data["pm_date"])
    ? trim($data["pm_date"])
    : "";

$rate = trim($data["rate"] ?? "");

if ($id === "" || $acronym === "" || $instrumentName === "") {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Acronym and instrument name are required"
        )
    );

    $conn->close();
    exit();
}

$checkSql = "UPDATE analytical_instrument SET acronym = ?, instrument_name = ?, model = ?, manufacturer = ?, svc_contract = ?, pm_date = ?, rate = ? WHERE id = ?";

$statement = $conn->prepare($checkSql);

if ($statement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to update instrument: " . $conn->error
        )
    );
    $conn->close();
    exit();
}

$statement->bind_param(
    "ssssssss",
    $acronym,
    $instrumentName,
    $model,
    $manufacturer,
    $serviceContract,
    $pmDate,
    $rate,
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
            "message" => "Failed to update instrument: " . $statement->error
    ]);
}

$statement->close();
$conn->close();

?>