import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../call/instrument_service.dart';
import '../forms/frminstrument.dart';

class AnalyticalManagementPage extends StatefulWidget {
  const AnalyticalManagementPage({super.key});

  @override
  State<AnalyticalManagementPage> createState() =>
      _AnalyticalManagementPageState();
}

class _AnalyticalManagementPageState extends State<AnalyticalManagementPage> {
  List<Map<String, dynamic>> instruments = [];

  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    loadInstruments();
  }

  Future<void> loadInstruments() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final List<Map<String, dynamic>> result =
          await InstrumentService.getInstruments();

      if (!mounted) {
        return;
      }

      setState(() {
        instruments = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> openAddInstrumentForm() async {
    final dynamic result = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return const FrmInstrument();
      },
    );

    if (result == true || result is Map) {
      await loadInstruments();
    }
  }

  Future<void> editInstrumentForm(Map<String, dynamic> instrument) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FrmInstrument(instrument: instrument);
      },
    );

    if (result == true) {
      await loadInstruments();
    }
  }

  //generate pdf
  Future<void> generatePdf() async {
    final pw.Document pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            'List of Analytical Instruments',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 15),
          pw.TableHelper.fromTextArray(
            columnWidths: const {
              0: pw.FlexColumnWidth(0.3), // ID
              1: pw.FlexColumnWidth(0.8), // Acronym
              2: pw.FlexColumnWidth(3.0), // Nama x
              3: pw.FlexColumnWidth(1.0), // Model
              4: pw.FlexColumnWidth(1.5), // Manufacturer
              //  5: pw.FlexColumnWidth(1.0), // Svc Contract x
              // 6: pw.FlexColumnWidth(1.0), // PM Date x
              5: pw.FlexColumnWidth(1.0), // Rate
            },
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerStyle: const pw.TextStyle(fontSize: 8),
            headers: const [
              'ID',
              'Acronym',
              'Instrument Full Name',
              'Model',
              'Manufacturer',
              //   'Svc Contract',
              //   'PM Date',
              'Rate',
            ],
            data: instruments.map((instrument) {
              return [
                displayValue(instrument, 'id'),
                displayValue(instrument, 'acronym'),
                displayValue(instrument, 'instrument_name'),
                displayValue(instrument, 'model'),
                displayValue(instrument, 'manufacturer'),
                //  displayValue(instrument, 'svc_contract'),
                //   displayValue(instrument, 'pm_date'),
                displayRate(instrument),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  String displayValue(Map<String, dynamic> instrument, String key) {
    final dynamic value = instrument[key];

    if (value == null) {
      return '-';
    }

    final String text = value.toString().trim();

    if (text.isEmpty || text.toLowerCase() == 'null') {
      return '-';
    }

    return text;
  }

  String displayRate(Map<String, dynamic> instrument) {
    final String rate = displayValue(instrument, 'rate');

    if (rate == '-') {
      return '-';
    }

    final double? rateValue = double.tryParse(rate);

    if (rateValue == null) {
      return 'RM $rate';
    }

    return 'RM ${rateValue.toStringAsFixed(2)}';
  }

  Widget buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.indigo),
          SizedBox(height: 15),
          Text('Loading instruments...'),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.science_outlined, size: 80, color: Colors.grey.shade500),
            const SizedBox(height: 15),
            const Text(
              'No Instrument Added Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Click 'Add Instrument' to add a new instrument.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: openAddInstrumentForm,
              icon: const Icon(Icons.add),
              label: const Text('Add Instrument'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.red),
            const SizedBox(height: 15),
            const Text(
              'Unable to Load Instruments',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadInstruments,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInstrumentTable() {
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.indigo.shade50),
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            dataRowMinHeight: 65,
            dataRowMaxHeight: 75,
            columnSpacing: 30,
            border: TableBorder.all(color: Colors.grey.shade300, width: 1),
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Acronym')),
              DataColumn(label: Text('Instrument Full Name')),
              DataColumn(label: Text('Model')),
              DataColumn(label: Text('Manufacturer')),
              DataColumn(label: Text('Svc Contract')),
              DataColumn(label: Text('PM Date')),
              DataColumn(label: Text('Rate')),
              DataColumn(label: Text('action')),
            ],
            rows: instruments.map<DataRow>((Map<String, dynamic> instrument) {
              return DataRow(
                cells: [
                  DataCell(Text(displayValue(instrument, 'id'))),
                  DataCell(
                    Text(
                      displayValue(instrument, 'acronym'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 230,
                      child: Text(displayValue(instrument, 'instrument_name')),
                    ),
                  ),
                  DataCell(Text(displayValue(instrument, 'model'))),
                  DataCell(
                    SizedBox(
                      width: 180,
                      child: Text(displayValue(instrument, 'manufacturer')),
                    ),
                  ),
                  DataCell(Text(displayValue(instrument, 'svc_contract'))),
                  DataCell(Text(displayValue(instrument, 'pm_date'))),
                  DataCell(Text(displayRate(instrument))),
                  DataCell(
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        color: Color.fromARGB(255, 157, 181, 63),
                      ),
                      tooltip: 'Edit Instrument',
                      onPressed: () => editInstrumentForm(instrument),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget buildPageContent() {
    if (isLoading) {
      return buildLoadingState();
    }

    if (errorMessage.isNotEmpty) {
      return buildErrorState();
    }

    if (instruments.isEmpty) {
      return buildEmptyState();
    }

    return buildInstrumentTable();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'List of analytical instruments subjected to backcharging',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${instruments.length} instrument(s)',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: isLoading ? null : loadInstruments,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: instruments.isEmpty ? null : generatePdf,
                icon: const Icon(Icons.print),
                label: const Text('Print List'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: openAddInstrumentForm,
                icon: const Icon(Icons.add),
                label: const Text('Add Instrument'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Card(
              elevation: 2,
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: double.infinity,
                child: buildPageContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
