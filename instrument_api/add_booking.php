<?php

header("Access-Control-Allow-Origin: " . chr(42));
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    http_response_code(200);
    exit();
}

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

$studentId = isset($data["student_id"])
    ? intval($data["student_id"])
    : 0;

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

if (
    $studentId <= 0 ||
    $instrumentId <= 0 ||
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

$instrumentStatement->bind_param(
    "i",
    $instrumentId
);

$instrumentStatement->execute();

$instrumentResult =
    $instrumentStatement->get_result();

if ($instrumentResult->num_rows === 0) {
    http_response_code(404);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Instrument was not found"
        )
    );

    $instrumentStatement->close();
    $conn->close();
    exit();
}

$instrument = $instrumentResult->fetch_assoc();

$rate = floatval($instrument["rate"]);
$instrumentStatement->close();

$durationHours =
    ($endDateTime->getTimestamp() - $startDateTime->getTimestamp()) / 3600;
$charges = $durationHours * $rate;

$conflictSql = "
    SELECT id
    FROM instrument_usage
    WHERE instrument_id = ?
      AND usage_date = ?
      AND start_time < ?
      AND end_time > ?
      AND charges IS NOT NULL
";

$conflictStatement = $conn->prepare(
    $conflictSql
);

if ($conflictStatement === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to check instrument_usage availability"
        )
    );

    $conn->close();
    exit();
}

$conflictStatement->bind_param(
    "isss",
    $instrumentId,
    $usageDate,
    $EndTime,
    $StartTime
);

$conflictStatement->execute();
$conflictStatement->store_result();

if ($conflictStatement->num_rows > 0) {
    http_response_code(409);

    echo json_encode(
        array(
            "success" => false,
            "message" => "This instrument is already booked during the selected time"
        )
    );

    $conflictStatement->close();
    $conn->close();
    exit();
}

$conflictStatement->close();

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

$statement->bind_param(
    "iisssd",
    $studentId,
    $instrumentId,
    $usageDate,
    $StartTime,
    $EndTime,
    $charges
);
if ($statement->execute()) {
    http_response_code(200);
    echo json_encode(
        array(
            "success" => true,
            "message" => "Booking successfully added",
            "id" => $conn->insert_id,
            "start_time" => $StartTime,
            "end_time" => $EndTime,
            "charges" => number_format($charges, 2, ".", "")
        ),
        JSON_UNESCAPED_UNICODE
    );
} else {
    http_response_code(500);
    echo json_encode(
        array(
            "success" => false,
            "message" => "Failed to save instrument_usage: " . $statement->error
        )
    );
}

$statement->close();
$conn->close();

?>