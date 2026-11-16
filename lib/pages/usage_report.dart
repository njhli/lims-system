import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../call/usage_service.dart';

class UsageReportPage extends StatefulWidget {
  const UsageReportPage({super.key});

  @override
  State<UsageReportPage> createState() => _UsageReportPageState();
}

class _UsageReportPageState extends State<UsageReportPage> {
  List<Map<String, dynamic>> records = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final List<Map<String, dynamic>> usages =
          await UsageService.getUsageRecords();

      final List<Map<String, dynamic>> reportRecords = usages.map((usage) {
        final String acronym =
            usage['instrument_acronym']?.toString().trim() ?? '';
        final String instrumentName =
            usage['instrument_name']?.toString().trim() ?? '';

        return <String, dynamic>{
          'student_name': usage['student_name']?.toString() ?? '-',
          'instrument_name': [
            acronym,
            instrumentName,
          ].where((name) => name.isNotEmpty).join(' - '),
          'usage_date': usage['usage_date']?.toString() ?? '-',
          'actual_start_time': usage['actual_start_time']?.toString() ?? '-',
          'actual_end_time': usage['actual_end_time']?.toString() ?? '-',
          'total_hours': usage['total_hours']?.toString() ?? '-',
          'rate_per_hour': usage['rate_per_hour']?.toString() ?? '-',
          'total_charge': usage['total_charge']?.toString() ?? '-',
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        records = reportRecords;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception:', '').trim();
      });
    }
  }

Future<void> showReportOptions() async {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  String selectedType = 'supervisor';

  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final selection = await showDialog<Map<String, Object>>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text('Generate Report'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  value: selectedMonth,
                  decoration: const InputDecoration(labelText: 'Select Month'),
                  items: List.generate(
                    12,
                    (index) => DropdownMenuItem(
                      value: index + 1,
                      child: Text(months[index]),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedMonth = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: selectedYear,
                  decoration: const InputDecoration(labelText: 'Select Year'),
                  items: List.generate(
                    10,
                    (index) {
                      final year = DateTime.now().year - index;
                      return DropdownMenuItem(
                        value: year,
                        child: Text('$year'),
                      );
                    },
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedYear = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Report Type'),
                  items: const [
                    DropdownMenuItem(
                      value: 'department',
                      child: Text('By Department'),
                    ),
                    DropdownMenuItem(
                      value: 'supervisor',
                      child: Text('By Supervisor'),
                    ),
                    DropdownMenuItem(
                      value: 'student',
                      child: Text('By Student'),
                    ),
                    DropdownMenuItem(
                      value: 'instrument',
                      child: Text('By Instrument'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => selectedType = value);
                    }
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext, <String, Object>{
                    'month': selectedMonth,
                    'year': selectedYear,
                    'type': selectedType,
                  });
                },
                child: const Text('Generate'),
              ),
            ],
          );
        },
      );
    },
  );

  if (selection == null) return;

  final String endpoint = switch (selection['type']) {
    'department' => 'generate_department_report.php',
    'supervisor' => 'generate_sv_report.php',
    'student' => 'generate_student_report.php',
    'instrument' => 'generate_instrument_report.php',
    _ => throw ArgumentError.value(
        selection['type'],
        'type',
        'Unsupported report type',
      ),
  };
  final Uri reportUri = Uri.parse(
    '${UsageService.baseUrl}/$endpoint',
  ).replace(
    queryParameters: {
      'month': selection['month'].toString(),
      'year': selection['year'].toString(),
    },
  );
  final bool opened = await launchUrl(
    reportUri,
    mode: LaunchMode.externalApplication,
  );
  if (!opened && mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the report.')),
    );
  }
}

  String valueOf(Map<String, dynamic> record, String key) {
    final String value = record[key]?.toString().trim() ?? '';
    return value.isEmpty || value.toLowerCase() == 'null' ? '-' : value;
  }

  String formatMoney(String value) {
    final double? amount = double.tryParse(value);
    return amount == null ? '-' : 'RM ${amount.toStringAsFixed(2)}';
  }

  double get totalCharge => records.fold<double>(0, (total, record) {
    return total +
        (double.tryParse(record['total_charge']?.toString() ?? '') ?? 0);
  });

  Future<void> generatePdf() async {
    final pw.Document pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'Usage Report',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Student',
              'Instrument',
              'Date',
              'Hours',
              'Rate / Hour',
              'Total Charge',
            ],
            data: records.map((record) {
              return [
                valueOf(record, 'student_name'),
                valueOf(record, 'instrument_name'),
                valueOf(record, 'usage_date'),
                valueOf(record, 'total_hours'),
                formatMoney(valueOf(record, 'rate_per_hour')),
                formatMoney(valueOf(record, 'total_charge')),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Total charge: RM ${totalCharge.toStringAsFixed(2)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  Widget buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: loadReport,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (records.isEmpty) {
      return const Center(child: Text('No usage records found.'));
    }

    return ListView.builder(
      itemCount: records.length,
      itemBuilder: (context, index) {
        final Map<String, dynamic> record = records[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(
              '${valueOf(record, 'student_name')} - '
              '${valueOf(record, 'instrument_name')}',
            ),
            subtitle: Text(
              'Date: ${valueOf(record, 'usage_date')}'
              ' | Hours: ${valueOf(record, 'total_hours')}',
            ),
            trailing: Text(
              formatMoney(valueOf(record, 'total_charge')),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total: RM ${totalCharge.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed:
                    isLoading || errorMessage.isNotEmpty || records.isEmpty
                    ? null
                    : showReportOptions,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Generate report'),
              ),
            ],
          ),
        ),
        Expanded(child: buildContent()),
      ],
    );
  }
}
