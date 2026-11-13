<?php

header("Access-Control-Allow-Origin: " . chr(42));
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

$studentId = isset($data["student_id"])? intval($data["student_id"]): 0;
$rawInstrumentIds = $data["instrument_ids"] ?? (
    isset($data["instrument_id"]) ? array($data["instrument_id"]) : null
);
$usageDate = isset($data["usage_date"])? trim($data["usage_date"]): "";
$StartTime =isset($data["start_time"])? trim($data["start_time"]): "";
$EndTime =isset($data["end_time"])? trim($data["end_time"]): "";

$instrumentIds = array();

if (is_array($rawInstrumentIds)) {
    foreach ($rawInstrumentIds as $value) {
        if (!is_string($value) && !is_int($value)) {
            http_response_code(400);
            echo json_encode(array(
                "success" => false,
                "message" => "Invalid instrument ID"
            ));
            $conn->close();
            exit();
        }

        $instrumentId = filter_var($value, FILTER_VALIDATE_INT);

        if ($instrumentId === false || $instrumentId <= 0) {
            http_response_code(400);
            echo json_encode(array(
                "success" => false,
                "message" => "Invalid instrument ID"
            ));
            $conn->close();
            exit();
        }

        if (!in_array($instrumentId, $instrumentIds, true)) {
            $instrumentIds[] = $instrumentId;
        }
    }
}

if (
    $studentId <= 0 ||
    count($instrumentIds) === 0 ||
    $usageDate === "" ||
    $StartTime === "" ||
    $EndTime === ""
) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Student, instrument, usage date, start time and end time are required"
        )
    );

    exit();
}

$startDateTime = DateTime::createFromFormat("!H:i:s", $StartTime);
$endDateTime = DateTime::createFromFormat("!H:i:s", $EndTime);

if (
    $startDateTime === false ||
    $endDateTime === false ||
    $startDateTime->format("H:i:s") !== $StartTime ||
    $endDateTime->format("H:i:s") !== $EndTime ||
    $endDateTime <= $startDateTime
) {
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "End time must be later than start time, using HH:MM:SS format"
        )
    );

    exit();
}

$studentSql = "
    SELECT id
    FROM student
    WHERE id = ?
";

$studentStatement = $conn->prepare($studentSql);

if ($studentStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to validate student"
        )
    );

    $conn->close();
    exit();
}

$studentStatement->bind_param(
    "i",
    $studentId
);

$studentStatement->execute();
$studentStatement->store_result();

if ($studentStatement->num_rows === 0) {
    http_response_code(404);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Student was not found"
        )
    );

    $studentStatement->close();
    $conn->close();
    exit();
}

$studentStatement->close();

$instrumentSql = "
    SELECT rate
    FROM analytical_instrument
    WHERE id = ?
";

$instrumentStatement = $conn->prepare(
    $instrumentSql
);

if ($instrumentStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to validate instrument"
        )
    );

    $conn->close();
    exit();
}

$durationHours =
    ($endDateTime->getTimestamp() - $startDateTime->getTimestamp()) / 3600;

$sql = "
    INSERT INTO instrument_usage (
        student_id,
        instrument_id,
        usage_date,
        start_time,
        end_time,
        charges
    ) VALUES (?, ?, ?, ?, ?, ?)
";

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

$lookupInstrumentId = 0;
$instrumentRate = null;
$instrumentStatement->bind_param("i", $lookupInstrumentId);
$instrumentStatement->bind_result($instrumentRate);

$insertStudentId = $studentId;
$insertInstrumentId = 0;
$insertUsageDate = $usageDate;
$insertStartTime = $StartTime;
$insertEndTime = $EndTime;
$charges = 0.0;
$statement->bind_param(
    "iisssd",
    $insertStudentId,
    $insertInstrumentId,
    $insertUsageDate,
    $insertStartTime,
    $insertEndTime,
    $charges
);

$bookingIds = array();
$conn->begin_transaction();

foreach ($instrumentIds as $instrumentId) {
    $lookupInstrumentId = $instrumentId;

    if (!$instrumentStatement->execute()) {
        $conn->rollback();
        http_response_code(500);
        echo json_encode(array(
            "success" => false,
            "message" => "Unable to validate instrument"
        ));
        $instrumentStatement->close();
        $statement->close();
        $conn->close();
        exit();
    }

    $instrumentStatement->store_result();

    if ($instrumentStatement->num_rows === 0) {
        $conn->rollback();
        http_response_code(404);
        echo json_encode(array(
            "success" => false,
            "message" => "An instrument was not found"
        ));
        $instrumentStatement->free_result();
        $instrumentStatement->close();
        $statement->close();
        $conn->close();
        exit();
    }

    $instrumentStatement->fetch();
    $charges = $durationHours * floatval($instrumentRate);
    $instrumentStatement->free_result();

    $insertInstrumentId = $instrumentId;

    if (!$statement->execute()) {
        $conn->rollback();
        http_response_code(500);
        echo json_encode(array(
            "success" => false,
            "message" => "Failed to save bookings"
        ));
        $instrumentStatement->close();
        $statement->close();
        $conn->close();
        exit();
    }

    $bookingIds[] = $conn->insert_id;
}

$conn->commit();

http_response_code(200);
echo json_encode(
    array(
        "success" => true,
        "message" => "Bookings successfully added",
        "ids" => $bookingIds
    ),
    JSON_UNESCAPED_UNICODE
);

$instrumentStatement->close();
$statement->close();
$conn->close();

?>