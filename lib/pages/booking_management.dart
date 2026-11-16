import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../call/booking_service.dart';
import '../forms/frmbooking.dart';
import '../call/usage_service.dart';

class BookingManagementPage extends StatefulWidget {
  const BookingManagementPage({super.key});

  @override
  State<BookingManagementPage> createState() => _BookingManagementPageState();
}

class _BookingManagementPageState extends State<BookingManagementPage> {
  List<Map<String, dynamic>> bookings = [];

  bool isLoading = true;
  String errorMessage = '';
  String search = '';

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final List<Map<String, dynamic>> result =
          await BookingService.getBookings();

      if (!mounted) {
        return;
      }

      setState(() {
        bookings = result;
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

  List<Map<String, dynamic>> get searchbookings{
    final String query = search.trim().toLowerCase();
    if (query.isEmpty){
      return bookings;
    }
    return bookings.where((booking){
      final String studentName = booking['student_name']?.toString().toLowerCase()??'';
      final String instrumentName = booking['instrument_name']?.toString().toLowerCase()??'';
      final String instrumentAcronym = booking['instrument_acronym']?.toString().toLowerCase()??'';

      return studentName.contains(query)||instrumentName.contains(query)||instrumentAcronym.contains(query);
    }).toList();
  }

  Future<void> openBookingForm() async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const FrmBooking();
      },
    );

    if (result == true) {
      await loadBookings();
    }
  }

  Future<void> editBookingForm(Map<String, dynamic> booking) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return FrmBooking(booking: booking);
      },
    );

    if (result == true) {
      await loadBookings();
    }
  }

  Future<void> deleteBooking(Map<String, dynamic> booking) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete Booking?'),
      content: Text(
        'Delete the booking for ${getValue(booking, 'student_name')}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    await BookingService.deleteBooking(
      bookingId: booking['id']?.toString() ?? '',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking deleted.')),
    );

    await loadBookings();
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Unable to delete booking: '
          '${error.toString().replaceFirst('Exception: ', '')}',
        ),
      ),
    );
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

  String getValue(Map<String, dynamic> booking, String key) {
    final String value = booking[key]?.toString().trim() ?? '';

    if (value.isEmpty || value.toLowerCase() == 'null') {
      return '-';
    }

    return value;
  }

  String formatMoney(Map<String, dynamic> booking, String key) {
    final String value = getValue(booking, key);

    if (value == '-') {
      return '-';
    }

    final double? amount = double.tryParse(value);

    if (amount == null) {
      return 'RM $value';
    }

    return 'RM ${amount.toStringAsFixed(2)}';
  }

  String formatTime(Map<String, dynamic> booking, String key) {
    final String value = getValue(booking, key);

    if (value == '-') {
      return '-';
    }

    final List<String> parts = value.split(':');

    if (parts.length < 2) {
      return value;
    }

    return '${parts[0]}:${parts[1]}';
  }

  Widget buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.indigo),
          SizedBox(height: 15),
          Text('Loading bookings...'),
        ],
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
              'Unable to Load Bookings',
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
              onPressed: loadBookings,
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

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 15),
            const Text(
              'No Booking Added Yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Click 'Add Booking' to create a new booking.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: openBookingForm,
              icon: const Icon(Icons.add),
              label: const Text('Add Booking'),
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

  Widget buildBookingTable(List<Map<String, dynamic>>displayedbookings) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.indigo.shade50),
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          border: TableBorder.all(color: Colors.grey.shade300),
          dataRowMinHeight: 65,
          dataRowMaxHeight: 80,
          columnSpacing: 25,
          columns: const [
            DataColumn(label: Text('ID')),
            DataColumn(label: Text('Student')),
            DataColumn(label: Text('Instrument')),
            DataColumn(label: Text('Usage Date')),
            DataColumn(label: Text('Start Time')),
            DataColumn(label: Text('End Time')),
            DataColumn(label: Text('Rate / Hour')),
            DataColumn(label: Text('Charge')),
            DataColumn(label: Text('Actions')),
          ],
          rows: displayedbookings.map<DataRow>((Map<String, dynamic> booking) {
            return DataRow(
              cells: [
                DataCell(Text(getValue(booking, 'id'))),
                DataCell(
                  SizedBox(
                    width: 180,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getValue(booking, 'student_name'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          getValue(booking, 'student_email'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 210,
                    child: Text(
                      '${getValue(booking, 'instrument_acronym')} - ${getValue(booking, 'instrument_name')}',
                    ),
                  ),
                ),
                DataCell(Text(getValue(booking, 'usage_date'))),
                DataCell(Text(formatTime(booking, 'start_time'))),
                DataCell(Text(formatTime(booking, 'end_time'))),
                DataCell(Text('${formatMoney(booking, 'rate_per_hour')}/hr')),
                DataCell(
                  Text(
                    formatMoney(booking, 'estimated_charge'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(
                  Row(mainAxisSize: MainAxisSize.min,
                  children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Color.fromARGB(255, 157, 181, 63)),
                    tooltip: 'Edit',
                    onPressed: () => editBookingForm(booking),),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Remove',
                    onPressed: () => deleteBooking(booking),
                  ),
                  ],)
                  ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget buildContent() {
    if (isLoading) {
      return buildLoadingState();
    }

    if (searchbookings.isEmpty) {
  return const Center(
    child: Text('No matching bookings found.'),
  );
}

    if (errorMessage.isNotEmpty) {
      return buildErrorState();
    }

    if (bookings.isEmpty) {
      return buildEmptyState();
    }

    return buildBookingTable(searchbookings);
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
            'Instrument Usage',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            '${bookings.length} booking(s)',
            style: TextStyle(color: Colors.grey.shade700),
          ),

          const SizedBox(height: 20),

          Row(

            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: isLoading ? null : loadBookings,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
              ),

              const SizedBox(width: 10),
                OutlinedButton.icon(
                onPressed: showReportOptions,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Generate Report'),
              ),

              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: openBookingForm,
                icon: const Icon(Icons.add),
                label: const Text('Add Booking'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),

            SizedBox(width: 320,child: 
              TextField(
              decoration: InputDecoration(
                hintText: 'search',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: search.isEmpty?null: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {setState((){search = '';});
                  },
                ),
              ),
              onChanged: (value) {setState(() {
                search = value;
              });},
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: Card(
              elevation: 2,
              clipBehavior: Clip.antiAlias,
              child: SizedBox(width: double.infinity, child: buildContent()),
            ),
          ),
        ],
      ),
    );
  }
}
