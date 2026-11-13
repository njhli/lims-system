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

$sql = "
    SELECT
        instrument_usage.id,
        instrument_usage.student_id,
        student.full_name AS student_name,
        student.email_address AS student_email,

        instrument_usage.instrument_id,
        analytical_instrument.acronym AS instrument_acronym,
        analytical_instrument.instrument_name,

        instrument_usage.usage_date,
        instrument_usage.start_time,
        instrument_usage.end_time,
        analytical_instrument.rate AS rate,
        instrument_usage.charges,
        instrument_usage.created_at

    FROM instrument_usage

    INNER JOIN student
        ON student.id = instrument_usage.student_id

    INNER JOIN analytical_instrument
        ON analytical_instrument.id = instrument_usage.instrument_id

    ORDER BY
        instrument_usage.usage_date DESC,
        instrument_usage.start_time DESC,
        instrument_usage.id DESC
";

$result = $conn->query($sql);

if ($result === false) {
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" =>
                "Failed to retrieve bookings: " . $conn->error,
            "data" => array()
        )
    );

    $conn->close();
    exit();
}

$bookings = array();

while ($row = $result->fetch_assoc()) {
    $startTime = $row["start_time"];
    $endTime = $row["end_time"];
    $rate = floatval($row["rate"]);
    $charges = $row["charges"] !== null
        ? floatval($row["charges"])
        : null;

    if ($charges === null) {
        $startDateTime = DateTime::createFromFormat(
            "!H:i:s",
            $startTime
        );
        $endDateTime = DateTime::createFromFormat(
            "!H:i:s",
            $endTime
        );

        if ($startDateTime === false || $endDateTime === false) {
            http_response_code(500);
            echo json_encode(
                array(
                    "success" => false,
                    "message" => "Invalid booking time found while calculating charges",
                    "data" => array()
                )
            );

            $result->free();
            $conn->close();
            exit();
        }

        $durationHours =
            ($endDateTime->getTimestamp() -
                $startDateTime->getTimestamp()) / 3600;
        $charges = $durationHours * $rate;
    }

    $instrument_usage = array(
        "id" => $row["id"],

        "student_id" => $row["student_id"],

        "student_name" =>
            $row["student_name"],

        "student_email" =>
            $row["student_email"],

        "instrument_id" =>
            $row["instrument_id"],

        "instrument_acronym" =>
            $row["instrument_acronym"],

        "instrument_name" =>
            $row["instrument_name"],

        "usage_date" =>
            $row["usage_date"],

        "start_time" =>
            $startTime,

        "end_time" =>
            $endTime,

        "rate_per_hour" =>
            number_format(
                $rate,
                2,
                ".",
                ""
            ),

        "estimated_charge" =>
            number_format(
                $charges,
                2,
                ".",
                ""
            ),
        
        "created_at" =>
            $row["created_at"]
    );

    array_push( $bookings, $instrument_usage );
}

http_response_code(200);

echo json_encode(
    array(
        "success" => true,
        "message" =>
            "Bookings retrieved successfully",
        "data" => $bookings
    ),
    JSON_UNESCAPED_UNICODE
);

$result->free();
$conn->close();

?>