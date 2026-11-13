<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] == "OPTIONS") {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/config/cors.php';
require_once "db.php";

if ($_SERVER["REQUEST_METHOD"] != "POST") {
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

if ($data === null) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Invalid JSON data"
        )
    );

    exit();
}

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


if ($acronym == "" || $instrumentName == "") {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Acronym and instrument name are required"
        )
    );

    exit();
}

if ($pmDate == "") {
    $pmDate = null;
}

if ($rate == "") {
    $rateValue = 0.00;
} elseif (!is_numeric($rate)) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Rate must be a valid number"
        )
    );

    exit();
} else {
    $rateValue = (float) $rate;
}

$sql = "INSERT INTO analytical_instrument (
            acronym,
            instrument_name,
            model,
            manufacturer,
            svc_contract,
            pm_date,
            rate
        ) VALUES (?, ?, ?, ?, ?, ?, ?)";

$stmt = $conn->prepare($sql);

if ($stmt === false) {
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

$stmt->bind_param(
    "sssssdd",
    $acronym,
    $instrumentName,
    $model,
    $manufacturer,
    $serviceContract,
    $pmDate,
    $rateValue,
);

if ($stmt->execute()) {
    http_response_code(200);

    echo json_encode(
        array(
            "success" => true,
            "message" => "Instrument successfully added",
            "id" => $conn->insert_id,
            "rate" => number_format($rateValue, 2, ".", ""),
        )
    );
} else {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to save instrument: " . $stmt->error
        )
    );
}

$stmt->close();
$conn->close();

?>