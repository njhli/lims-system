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

$templatePath = __DIR__ . '/templates/instrument_report_template.docx';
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
        ai.id AS instrument_id,
        ai.instrument_name,
        ai.acronym,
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
    JOIN analytical_instrument AS ai ON ai.id = iu.instrument_id
    WHERE iu.usage_date >= ? AND iu.usage_date < ?
    GROUP BY ai.id, ai.acronym
    ORDER BY ai.acronym";

    $stmt = $conn->prepare($sql);
    if ($stmt === false) {
        throw new RuntimeException('Unable to prepare instrument report query: ' . $conn->error);
    }

    $stmt->bind_param('ss', $startDate, $endDate);
    if (!$stmt->execute()) {
        throw new RuntimeException('Unable to run instrument report query: ' . $stmt->error);
    }

    $result = $stmt->get_result();
 
$reportId = bin2hex(random_bytes(8));
$outputFile = $outputDir . '/Instrument_report_' . $reportId . '.docx';
$pdfFile = $outputDir . '/Instrument_report_' . $reportId . '.pdf';
$instruments = [];
$overallCharges = 0.0;

while ($row = $result->fetch_assoc()) {
    $charges = (float) $row['total_charges'];
    $rows []= [
    'row_instrument' => escapeTemplateValue($row['instrument_name']),
    'row_acronym'=> escapeTemplateValue($row['acronym']),
    'row_usage' => escapeTemplateValue((string) $row['total_usage']),
    'row_hours' => escapeTemplateValue(number_format((float) $row['total_hours'], 2)),
    'row_charges' => escapeTemplateValue('RM ' . number_format($charges, 2)),
    ];
    
    $overallCharges += $charges;
}

    $result->free();
    $stmt->close();

$instruments = array_values($instruments);

    $template->cloneRowAndSetValues('row_instrument',$rows);

$template->setValue(
    'overall_charges',
    escapeTemplateValue('RM ' . number_format($overallCharges, 2))
);

$template->saveAs($outputFile);

$pdfFile = $outputDir . '/Instrument_report_' . $reportId . '.pdf';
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
header('Content-Disposition: attachment; filename="Instrument_report.pdf"');
header('Content-Length: ' . filesize($pdfFile));

readfile($pdfFile);
} catch (Throwable $e) {
    http_response_code(500);
    echo 'Failed to generate report: ' . $e->getMessage();
} finally {
    $conn->close();
}