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
date_default_timezone_set("Asia/Kuala_Lumpur");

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

    echojson_encode(
        array(
            "success" => false,
            "message" => "Valid booking ID is required"
        )
    );
    exit();
}

$conn->begin_transaction();

try{
    $usageSql = " SELECT
    usage_record.id AS usage_id,
    usage_record.booking_id,
    usage_record.actual_start_time,
    usage_record.actual_end_time,
    usage_record.remarks,
    booking.rate_per_hour,
    booking.usage_date,
    booking.scheduled_start_time,
    booking.scheduled_end_time,
    student.full_name AS student_name,
    student.email_address AS student_email,
    analytical_instrument.acronym AS instrument_acronym,
    analytical_instrument.instrument_name
    FROM usage_record INNER JOIN booking ON booking.id = usage_record.booking_id
    INNER JOIN student ON student.id = booking.student_id
    INNER JOIN analytical_instrument ON analytical_instrument.id = booking.instrument_id
    WHERE usage_record.booking_id = ?
    FOR UPDATE";

    $usageStatement = $conn->prepare(
        $usageSql
    );
    if ($usageStatement === false){
        throw new Exception(
            "unable to prepare usage quesry:" .
            $conn->error
        );
    }
    $usageStatement->bind_param(
        "i", $bookingId
    );
    $usageStatement->execute();
    $usageResult = $usageStatement->get_result();
    if ($usageResult->num_rows===0){
        $usageStatement->close();
        $conn->rollback();
        http_response_code(404);
        echo json_encode(
            array(
                "success"=>false,
                "message"=>"usage has not been started for this booking"
            )
        );
        $conn->close();
        exit();
    }
    $usage = $usageResult->fetch_assoc();
    $usageStatement->close();
    if ($usage["actual_start_time"]===null){
        $conn->rollback();
        http_response_code(400);
        echo json_encode(
            array(
                "success"=>false,
                "message"=> "actual start time is missing"
            )
        );
        $conn->close();
        exit();
    }
    if ($usage["actual_end_time"] !== null){
        $conn->rollback();
        http_response_code(409);
        echo json_encode(
            array(
            "success"=>false,
            "message"=> "this usage record has already completes",
            "usage_id"=> $usage["usage_id"],
            "actual_start_time"=>$usage["actual_start_time"],
            "actual_end_time"=>$usage["actual_end_time"]
            )

        );
        $conn->close();
        exit();
    }
    $actualStartTime =
    new DateTime(
        $usage["actual_start_time"]
    );
    $actualEndTime = new DateTime(
        "now", new DateTimeZone("Asia/Kuala_Lumpur")
    );
    $actualStartTimestamp = $actualStartTime->getTimestamp();
    $actualEndTimestamp = $actualEndTime->getTimestamp();
    $differenceInSeconds = $actualEndTimestamp - $actualStartTimestamp;
    if ($differenceInSeconds < 0){
        $conn->rollback();
        http_response_code(400);
            echo json_encode(
        array(
            "success" => false,
            "message" => "end time cannot be earlier than start time"
        )
    );
    $conn->close();
    exit();
    }
    $totalMinutes = 
    intval(
        ceil(
            $differenceInSeconds / 60
        )
    );
    $totalHours = $totalMinutes / 60;
    $ratePerHour =
    floatval(
        $usage["rate_per_hour"]
    );
    $totalCharge = $totalHours * $ratePerHour;
    $formattedEndTime = $actualEndTime->format ("Y-m-d H:i:s");
    $existingRemarks =
    isset($usage["remarks"]) ? trim($usage["remarks"]) : "";
    if ($remarks === ""){
        $finalRemarks = $existingRemarks; //maybe
    } elseif ($existingRemarks === ""){
        $finalRemarks = $remarks;
    } else {
        $finalRemarks = $existingRemarks . "|" . $remarks;
    }
    $updateSql =
    " UPDATE usage_record SET actual_end_time =?,
    total_minutes=?,
    total_hours=?,
    total_charge=?,
    remarks=?
    WHERE booking_id=? AND actual_end_time IS NULL";
    $updateStatement = $conn->prepare($updateSql);
    if ($updateStatement == false){
        throw new Exception (
            "unable to prepare usage update:" . //maybe
            $conn->error
        );
    }
    $updateStatement->bind_param(
        "sidssi",
        $formattedEndTime,
        $totalMinutes,
        $totalHours,
        $totalCharge,
        $finalRemarks,
        $bookingId
    );
    $updateStatement->execute();
    if($updateStatement->affected_rows !== 1){
        $updateStatement->close();
        throw new Exception("usage record could not be completed");
    }
    $updateStatement->close();
    $conn->commit();
    http_response_code(200);
    echo json_encode(
        array(
            "success"=> true,
            "message"=>"instrument usage successfully completed",
            "usage_id"=>$usage["usage_id"],
            "booking_id"=>$bookingId,
            "student_name"=>$usage["student_name"],
            "student_email"=>$usage["student_email"],
            "instrument_acronym"=>$usage["instrument_acronym"],
            "instrument_name"=>$usage["instrument_name"],
            "usage_date"=>$usage["usage_date"],
            "scheduled_start_time"=>$usage["scheduled_start_time"],
            "scheduled_end_time"=>$usage["scheduled_end_time"],
            "actual_start_time"=>$usage["actual_start_time"],
            "actual_end_time"=>$formattedEndTime,
            "total_minutes"=>$totalMinutes,
            "total_hours"=>number_format($totalHours, 2, ".", ""),
            "rate_per_hour"=>number_format($ratePerHour, 2,".", ""),
            "total_charge"=>number_format($totalCharge, 2, ".", ""),
            "remarks"=>$finalRemarks
        ),
        JSON_UNESCAPED_UNICODE
    );
} catch (Throwable $error){
    $conn->rollback();
    http_response_code(500);
    echo json_encode(
        array(
            "success"=> false,
            "message"=> "failed to complete usage:" . //maybe
            $error->getMessage()
        )
    );
}
$conn->close();

?>