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
            "message" => "Only POST request"
        )
    );

    exit();
}

$jsonData = file_get_contents("php://input");
$data = json_decode(
    $jsonData,
    true
);

if (!is_array($data)){
    http_response_code(400);
    echo json_encode(
        array(
            "success" => false,
            "message" => "Invalid JSON data"
        )
    );

    exit();
}

$bookingId = isset($data["booking_id"])
? intval($data["booking_id"])
: 0;

$remarks = isset($data["remarks"])
? trim($data["remarks"])
: "";

if ($bookingId <= 0){
    http_response_code(400);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Valid booking ID is required"
        )
    );
    exit();
}

$bookingSql = "
    SELECT
        booking.id,
        booking.usage_date,
        booking.scheduled_start_time,
        booking.scheduled_end_time,
        booking.rate_per_hour,
        student.full_name AS student_name,
        analytical_instrument.acronym AS instrument_acronym,
        analytical_instrument.instrument_name
    FROM booking

    INNER JOIN student
        ON student.id = booking.student_id

    INNER JOIN analytical_instrument
        ON analytical_instrument.id =
            booking.instrument_id

    WHERE booking.id = ? ";

$bookingStatement = $conn->prepare(
    $bookingSql
);

if ($bookingStatement === false){
    http_response_code(500);

    echo json_encode(
        array(
            "success" => false,
            "message" => "Unable to prepare query: ". $conn->error
        )
    );

    $conn->close();
    exit();
}

$bookingStatement->bind_param(
    "i",
    $bookingId
);

$bookingStatement->execute();
$bookingResult = $bookingStatement->get_result();

if ($bookingResult->num_rows === 0){
    http_response_code(404);
    echo json_encode(
        array(
            "success" => false,
            "message" => "booking not found"
        )
    );

    $bookingStatement->close();
    $conn->close();
    exit();
}

$booking = $bookingResult->fetch_assoc();
$bookingStatement->close();
$usagecheckSql = 
"SELECT id, actual_start_time, actual_end_time FROM usage_record WHERE booking_id = ?";
$usagecheckStatement = $conn->prepare(
    $usagecheckSql
);

if ($usagecheckStatement === false){
    http_response_code(500);
    echo json_encode(
        array(
            "success" => false,
            "message" => "unable to prepare quesry:" . $conn->error
        )
    );
    $conn->close();
    exit();
}
$usagecheckStatement->bind_param(
    "i", $bookingId
);

$usagecheckStatement->execute();
$usagecheckResult = $usagecheckStatement->get_result();

if ($usagecheckResult->num_rows > 0){
    $existingUsage = $usagecheckResult->fetch_assoc();
    $usagecheckStatement->close();
    http_response_code(409);

    if (
        $existingUsage["actual_end_time"] !== null
    ){
        echo json_encode(
            array(
                "success"=>false,
                "message"=> "this usage record has already been completed"
            )
        ); 
    } else {
        echo json_encode(
            array(
                "success"=> false,
                "message"=> "usage has already been started",
                "usage_id"=> $existingUsage["id"],
                "actual_start_time"=> $existingUsage["actual_start_time"]
            )
        );
    }
    $conn->close();
    exit();
}
$usagecheckStatement->close();
$insertSql = 
" INSERT INTO usage_record 
(booking_id, actual_start_time, remarks) VALUES 
(?, NOW(), ?)";
$insertStatement = $conn->prepare($insertSql);

if ($insertStatement === false){
    http_response_code(500);
    echo json_encode(
        array(
            "success"=>false,
            "message"=> "unable to prepare usage insert: " . $conn->error
        )
    );
    $conn->close();
    exit();
}
$insertStatement->bind_param(
    "is", $bookingId, $remarks
);
if (!$insertStatement->execute()){
    http_response_code(500);
    echo json_encode(
        array(
            "success"=>false,
            "message"=> "failed to start usage: " . $insertStatement->error
        )
    );
    $insertStatement->close();
    $conn->close();
    exit();
}
$usageId = $conn->insert_id;
$insertStatement->close();
$createdUsageSql = 
"SELECT id, booking_id, actual_start_time, actual_end_time, remarks, created_at FROM usage_record WHERE id = ?";
$createdUsageStatement = $conn->prepare(
    $createdUsageSql
);

if ($createdUsageStatement === false){
    http_response_code(200);

    echo json_encode(
        array(
            "success" => true,
            "message" => "instrument usage successfully started",
            "usage_id"=>$usageId,
            "student_name"=> $booking["student_name"],
            "instrument_acronym"=>$booking["instrument_acronym"],
            "instrument_name"=>$booking["instrument_name"]
        ),
        JSON_UNESCAPED_UNICODE
    );
    $conn->close();
    exit();
}
$createdUsageStatement->bind_param(
    "i", $usageId
);

$createdUsageStatement->execute();
$createdUsageResult = $createdUsageStatement->get_result();
$createdUsage = $createdUsageResult->fetch_assoc();
$createdUsageStatement->close();
http_response_code(200);
echo json_encode(
    array(
        "success"=> true,
        "message"=> "Instrument usage successfully started",
        "usage_id"=>$createdUsage["id"],
        "booking_id"=>$createdUsage["booking_id"],
        "actual_start_time"=>$createdUsage["actual_start_time"],
        "actual_end_time"=>$createdUsage["actual_end_time"],
        "remarks"=>$createdUsage["remarks"],
        "student_name"=>$booking["student_name"],
        "instrument_acronym"=>$booking["instrument_acronym"],
        "instrument_name"=>$booking["instrument_name"],
        "usage_date"=>$booking["usage_date"],
        "scheduled_start_time"=>$booking["scheduled_start_time"],
        "scheduled_end_time"=>$booking["scheduled_end_time"],
        "rate_per_hour"=>number_format(floatval($booking["rate_per_hour"]),
        2, ".", ""
        )
    ),
    JSON_UNESCAPED_UNICODE
);

$conn->close();

?>