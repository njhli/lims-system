<?php
require_once __DIR__ . '/config/cors.php';
require_once 'db.php';

$month = 11;
$year = 2026;

$sql = "
SELECT
    d.department,
    COUNT(DISTINCT s.id) AS total_students,
    COUNT(iu.id) AS total_usage,
    COALESCE(SUM(iu.duration),0) AS total_hours,
    COALESCE(SUM(iu.charges),0) AS total_charges
FROM instrument_usage iu
JOIN student s
    ON iu.student_id = s.id
JOIN department d
    ON s.department_id = d.id
WHERE MONTH(iu.usage_date) = ?
AND YEAR(iu.usage_date) = ?
GROUP BY d.id
";

$stmt = $conn->prepare($sql);

$stmt->bind_param("ii", $month, $year);

$stmt->execute();

$result = $stmt->get_result();

$data = [];

while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

echo json_encode(
    $data,
    JSON_PRETTY_PRINT
);