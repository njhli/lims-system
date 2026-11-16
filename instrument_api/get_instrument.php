<?php

header("Access-Control-Allow-Origin: " . chr(42));
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] == "OPTIONS") {
    http_response_code(200);
    exit();
}
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . "/db.php";

if ($_SERVER["REQUEST_METHOD"] != "GET") {
    http_response_code(405);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Only GET requests are allowed",
            "data" => array()
        )
    );

    exit();
}

$sql = "SELECT
            id,
            acronym,
            instrument_name,
            model,
            manufacturer,
            svc_contract,
            pm_date,
            rate,
            created_at
        FROM analytical_instrument
        ORDER BY id DESC";

$result = $conn->query($sql);

if ($result === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to retrieve instruments: " . $conn->error,
            "data" => array()
        )
    );

    $conn->close();
    exit();
}

$instruments = array();

while ($row = $result->fetch_assoc()) {
    $instrument = array(
        "id" => $row["id"],
        "acronym" => $row["acronym"],
        "instrument_name" => $row["instrument_name"],
        "model" => $row["model"],
        "manufacturer" => $row["manufacturer"],
        "svc_contract" => $row["svc_contract"],
        "pm_date" => $row["pm_date"],
        "rate" => number_format($row["rate"], 2, ".", ""),
        "created_at" => $row["created_at"]
    );

    array_push($instruments, $instrument);
}

http_response_code(200);

echo json_encode(
    array(
        "success" => true,
        "message" => "Instruments retrieved successfully",
        "data" => $instruments
    ),
    JSON_UNESCAPED_UNICODE
);

$result->free();
$conn->close();

?>