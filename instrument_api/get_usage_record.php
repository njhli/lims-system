<?php

header("Access-Control-Allow-Origin: *");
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
    $conn->close();
    exit();
}

$sql = "SELECT
    instrument_usage.id AS usage_id,
    instrument_usage.student_id,
    student.full_name AS student_name,
    student.email_address AS student_email,
    department.department AS student_department,
    supervisor.Supervisor_Name AS student_supervisor,
    instrument_usage.instrument_id,
    analytical_instrument.acronym AS instrument_acronym,
    analytical_instrument.instrument_name,
    analytical_instrument.model AS instrument_model,
    analytical_instrument.manufacturer AS instrument_manufacturer,
    instrument_usage.usage_date,
    instrument_usage.start_time AS actual_start_time,
    instrument_usage.end_time AS actual_end_time,
    CASE
        WHEN instrument_usage.start_time IS NOT NULL
            AND instrument_usage.end_time IS NOT NULL
        THEN TIMESTAMPDIFF(
            MINUTE,
            instrument_usage.start_time,
            instrument_usage.end_time
        )
        ELSE NULL
    END AS total_minutes,
    CASE
        WHEN instrument_usage.start_time IS NOT NULL
            AND instrument_usage.end_time IS NOT NULL
        THEN ROUND(
            TIME_TO_SEC(
                TIMEDIFF(
                    instrument_usage.end_time,
                    instrument_usage.start_time
                )
            ) / 3600,
            2
        )
        ELSE NULL
    END AS total_hours,
    analytical_instrument.rate AS rate_per_hour,
    instrument_usage.charges AS total_charge,
    instrument_usage.created_at AS usage_created_at
FROM instrument_usage
LEFT JOIN student
    ON student.id = instrument_usage.student_id
LEFT JOIN department
    ON department.id = student.department_id
LEFT JOIN supervisor
    ON supervisor.id = student.supervisor_id
LEFT JOIN analytical_instrument
    ON analytical_instrument.id = instrument_usage.instrument_id
ORDER BY
    instrument_usage.usage_date DESC,
    instrument_usage.start_time DESC,
    instrument_usage.id DESC";

$result = $conn->query($sql);
if ($result === false) {
    http_response_code(500);
    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to retrieve usage records: " . $conn->error,
            "data" => array()
        )
    );
    $conn->close();
    exit();
}

$usageRecords = array();
while ($row = $result->fetch_assoc()) {
    $actualStartTime = $row["actual_start_time"];
    $actualEndTime = $row["actual_end_time"];

    if ($actualStartTime !== null && $actualEndTime === null) {
        $usageState = "In progress";
    } elseif ($actualStartTime !== null && $actualEndTime !== null) {
        $usageState = "Complete";
    } else {
        $usageState = "Not Started";
    }

    $usageRecords[] = array(
        "usage_id" => $row["usage_id"],
        "student_id" => $row["student_id"],
        "student_name" => $row["student_name"],
        "student_email" => $row["student_email"],
        "student_department" => $row["student_department"],
        "student_supervisor" => $row["student_supervisor"],
        "instrument_id" => $row["instrument_id"],
        "instrument_acronym" => $row["instrument_acronym"],
        "instrument_name" => $row["instrument_name"],
        "instrument_model" => $row["instrument_model"],
        "instrument_manufacturer" => $row["instrument_manufacturer"],
        "usage_date" => $row["usage_date"],
        "actual_start_time" => $actualStartTime,
        "actual_end_time" => $actualEndTime,
        "total_minutes" => $row["total_minutes"] === null
            ? null
            : (int) $row["total_minutes"],
        "total_hours" => $row["total_hours"] === null
            ? null
            : number_format((float) $row["total_hours"], 2, ".", ""),
        "rate_per_hour" => $row["rate_per_hour"] === null
            ? null
            : number_format((float) $row["rate_per_hour"], 2, ".", ""),
        "total_charge" => $row["total_charge"] === null
            ? null
            : number_format((float) $row["total_charge"], 2, ".", ""),
        "usage_state" => $usageState,
        "usage_created_at" => $row["usage_created_at"]
    );
}

http_response_code(200);
echo json_encode(
    array(
        "success" => true,
        "message" => "Usage records retrieved successfully",
        "data" => $usageRecords
    ),
    JSON_UNESCAPED_UNICODE
);

$result->free();
$conn->close();
?>