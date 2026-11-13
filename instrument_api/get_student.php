<?php

header("Access-Control-Allow-Origin: " . chr(42));
header("Access-Control-Allow-Methods: GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(200);
    exit();
}
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . "/db.php";

if ($_SERVER["REQUEST_METHOD"] !== "GET") {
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
            s.id,
            s.full_name,
            s.department_id,
            d.department AS department_name,
            s.email_address,
            s.supervisor_id,
            sp.title AS supervisor_title,
            sp.Supervisor_Name AS supervisor_name,
            s.created_at
        FROM student AS s
        LEFT JOIN department AS d
            ON d.id = s.department_id
        LEFT JOIN supervisor AS sp
            ON sp.id = s.supervisor_id
        ORDER BY s.id DESC";

$result = $conn->query($sql);

if ($result === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to retrieve students: " . $conn->error,
            "data" => array()
        )
    );

    $conn->close();
    exit();
}

$students = array();

while ($row = $result->fetch_assoc()) {
    $students[] = array(
        "id" => $row["id"],
        "full_name" => $row["full_name"],
        "department_id" => $row["department_id"],
        "department_name" => $row["department_name"],
        "email_address" => $row["email_address"],
        "supervisor_id" => $row["supervisor_id"],
        "supervisor_title" => $row["supervisor_title"],
        "supervisor_name" => $row["supervisor_name"],
        "created_at" => $row["created_at"]
    );
}

http_response_code(200);

echo json_encode(
    array(
        "success" => true,
        "message" => "Students retrieved successfully",
        "data" => $students
    ),
    JSON_UNESCAPED_UNICODE
);

$result->free();
$conn->close();

?>