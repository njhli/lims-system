<?php

require_once __DIR__ . '/vendor/autoload.php';
require_once __DIR__ . '/config/cors.php';
require_once __DIR__ . '/db.php';

use PhpOffice\PhpWord\TemplateProcessor;

function escapeTemplateValue($charges)
{
    if ($charges === null) {
        return '';
    }

    return str_replace(
        ['&', '<', '>'],
        ['&amp;', '&lt;', '&gt;'],
        (string) $charges
    );
}

$templatePath = __DIR__ . '/templates/department_report_template2.docx';
$outputDir = __DIR__ . '/generated_reports';

if (!is_dir($outputDir)) {
    if (!mkdir($outputDir, 0777, true) && !is_dir($outputDir)) {
        throw new RuntimeException('Unable to create the report output directory.');
    }
}

try {
    $billingMonth = filter_input(INPUT_GET, 'month', FILTER_VALIDATE_INT);
    $year = filter_input(INPUT_GET, 'year', FILTER_VALIDATE_INT);
    
    if ( !is_int($billingMonth)|| $billingMonth < 1 || $billingMonth > 12 || !is_int($year) || $year < 2000 || $year > (int) date('Y')) {
    http_response_code(400);
    exit('Invalid month or year.');
    }

    $monthName = date('F', mktime(0, 0, 0, $billingMonth, 1, $year));
    $startDate = sprintf('%04d-%02d-01', $year, $billingMonth);
    $endDate = (new DateTimeImmutable($startDate))
        ->modify('+1 month')
        ->format('Y-m-d');

    $template = new TemplateProcessor($templatePath);

    $template->setValue('billing_month', escapeTemplateValue($monthName));
    $template->setValue('billing_year', escapeTemplateValue($year));
    $template->setValue('generated_date', escapeTemplateValue(date('d/m/Y')));

    $sql = "
    SELECT
        d.id AS department_id,
        d.department,
        ai.id AS instrument_id,
        ai.acronym,
        COUNT(DISTINCT iu.student_id) AS total_students,
        COUNT(iu.id) AS total_usage,
        COALESCE(SUM(
            CASE
                WHEN iu.start_time IS NOT NULL AND iu.end_time IS NOT NULL
                THEN TIME_TO_SEC(TIMEDIFF(iu.end_time, iu.start_time)) / 3600
                ELSE 0
            END
        ), 0) AS total_hours,
        COALESCE(SUM(iu.charges), 0) AS total_charges
    FROM instrument_usage AS iu
    JOIN student AS s ON s.id = iu.student_id
    JOIN department AS d ON d.id = s.department_id
    JOIN analytical_instrument AS ai ON ai.id = iu.instrument_id
    WHERE iu.usage_date >= ? AND iu.usage_date < ?
    GROUP BY d.id, d.department, ai.id, ai.acronym
    ORDER BY d.department, ai.acronym";

    $stmt = $conn->prepare($sql);
    if ($stmt === false) {
        throw new RuntimeException('Unable to prepare department report query: ' . $conn->error);
    }

    $stmt->bind_param('ss', $startDate, $endDate);
    if (!$stmt->execute()) {
        throw new RuntimeException('Unable to run department report query: ' . $stmt->error);
    }

    $result = $stmt->get_result();
$reportId = bin2hex(random_bytes(8));
$outputFile = $outputDir . '/Department_report_' . $reportId . '.docx';
$pdfFile = $outputDir . '/Department_report_' . $reportId . '.pdf';
$departments = [];
$overallCharges = 0.0;

while ($row = $result->fetch_assoc()) {
    $departmentId = (string) $row['department_id'];
    $charges = (float) $row['total_charges'];

    if (!isset($departments[$departmentId])) {
        $departments[$departmentId] = [
            'name' => $row['department'],
            'rows' => [],
            'total_charges' => 0.0,
        ];
    }

    $departments[$departmentId]['rows'][] = [
        'instrument' => $row['acronym'],
        'students' => (string) $row['total_students'],
        'usage' => (string) $row['total_usage'],
        'hours' => number_format((float) $row['total_hours'], 2),
        'charges' => 'RM ' . number_format($charges, 2),
    ];

    $departments[$departmentId]['total_charges'] += $charges;
    $overallCharges += $charges;
}

    $result->free();
    $stmt->close();

$departments = array_values($departments);

$template->cloneBlock(
    'department_block',
    count($departments),
    true,
    true
);

foreach ($departments as $index => $department) {
    $blockNo = $index + 1;

    $template->setValue(
        "department#$blockNo",
        escapeTemplateValue($department['name'])
    );

    $template->setValue(
        "department_total_charges#$blockNo",
        escapeTemplateValue(
            'RM ' . number_format($department['total_charges'], 2)
        )
    );

    $rows = [];

    foreach ($department['rows'] as $row) {
        $rows[] = [
            "row_instrument#$blockNo" => escapeTemplateValue($row['instrument']),
            "row_student#$blockNo" => escapeTemplateValue($row['students']),
            "row_usage#$blockNo" => escapeTemplateValue($row['usage']),
            "row_hours#$blockNo" => escapeTemplateValue($row['hours']),
            "row_charges#$blockNo" => escapeTemplateValue($row['charges']),
        ];
    }

    $template->cloneRowAndSetValues(
        "row_instrument#$blockNo",
        $rows
    );
}

$template->setValue(
    'overall_charges',
    escapeTemplateValue('RM ' . number_format($overallCharges, 2))
);

$template->saveAs($outputFile);

$pdfFile = $outputDir . '/Department_report_' . $reportId . '.pdf';
$sofficePath = 'C:\\Program Files\\LibreOffice\\program\\soffice.exe';

if (!is_file($sofficePath)) {
    throw new RuntimeException('LibreOffice executable was not found.');
}

if (!function_exists('exec')) {
    throw new RuntimeException('PHP exec() is disabled.');
}

$command = escapeshellarg($sofficePath)
    . ' --headless --convert-to pdf --outdir '
    . escapeshellarg($outputDir)
    . ' '
    . escapeshellarg($outputFile)
    . ' 2>&1';

exec($command, $conversionOutput, $exitCode);

if ($exitCode !== 0 || !is_file($pdfFile) || filesize($pdfFile) === 0) {
    throw new RuntimeException(
        'PDF conversion failed: ' . implode("\n", $conversionOutput)
    );
}

header('Content-Type: application/pdf');
header('Content-Disposition: attachment; filename="Department_report.pdf"');
header('Content-Length: ' . filesize($pdfFile));

readfile($pdfFile);

} catch (Throwable $e) {
    http_response_code(500);
    echo 'Failed to generate report: ' . $e->getMessage();
} finally {
    $conn->close();
}