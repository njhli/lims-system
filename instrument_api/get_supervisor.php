<?php

header("Access-Control-Allow-Origin: " . chr(42));
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(200);
    exit();
}

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode([
        "success" => false,
        "message" => "Only GET requests are allowed",
        "data" => []
    ]);
    exit();
}
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . "/db.php";

$sql = "SELECT
            s.id,
            s.title,
            s.Supervisor_Name AS supervisor_name,
            s.department_id,
            d.department AS department_name
        FROM supervisor AS s
        LEFT JOIN department AS d
            ON d.id = s.department_id
        ORDER BY s.id DESC";

$result = $conn->query($sql);

if ($result === false) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Failed to retrieve supervisors: " . $conn->error,
        "data" => []
    ]);
    $conn->close();
    exit();
}

$supervisors = [];

while ($row = $result->fetch_assoc()) {
    $supervisors[] = $row;
}

echo json_encode([
    "success" => true,
    "data" => $supervisors
]);

$result->free();
$conn->close();

?>