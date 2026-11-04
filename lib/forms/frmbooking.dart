import 'package:flutter/material.dart';

import '../call/booking_service.dart';
import '../call/instrument_service.dart';
import '../call/student_service.dart';

class FrmBooking extends StatefulWidget {
  const FrmBooking({super.key, this.booking});
  final Map<String, dynamic>? booking;

  @override
  State<FrmBooking> createState() => _FrmBookingState();
}

class _FrmBookingState extends State<FrmBooking> {
  final GlobalKey<FormState> formKey =
      GlobalKey<FormState>();

  final TextEditingController usageDateController =
      TextEditingController();

  final TextEditingController startTimeController =
      TextEditingController();
  final TextEditingController endTimeController =
      TextEditingController();

  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> instruments = [];

  String? selectedStudentId;
  String? selectedStudentName;
  String? selectedInstrumentId;

  bool isLoading = true;
  bool isSaving = false;
  String loadingError = '';

  @override
  void initState() {
    super.initState();

    final existing = widget.booking;
    if (existing != null) {
      usageDateController.text = existing['usage_date']?.toString() ?? '';
      startTimeController.text = existing['start_time']?.toString() ?? '';
      endTimeController.text = existing['end_time']?.toString() ?? '';
      selectedStudentId = existing['student_id']?.toString();
      selectedInstrumentId = existing['instrument_id']?.toString();
    }
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      loadingError = '';
    });

    try {
      final List<Map<String, dynamic>> studentList =
          await StudentService.getStudents();

      final List<Map<String, dynamic>> instrumentList =
          await InstrumentService.getInstruments();

      if (!mounted) {
        return;
      }

      setState(() {
        students = studentList;
        instruments = instrumentList;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        loadingError = error
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> selectDate() async {
    final DateTime today = DateTime.now();

    final DateTime? selectedDate =
        await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(
        today.year,
        today.month,
        today.day,
      ),
      lastDate: DateTime(
        today.year + 2,
        12,
        31,
      ),
    );

    if (selectedDate == null) {
      return;
    }

    final String year =
        selectedDate.year.toString();

    final String month =
        selectedDate.month
            .toString()
            .padLeft(2, '0');

    final String day =
        selectedDate.day
            .toString()
            .padLeft(2, '0');

    setState(() {
      usageDateController.text =
          '$year-$month-$day';
    });
  }

  Future<void> selectTime(
    TextEditingController controller,
  ) async {
    final TimeOfDay? selectedTime =
        await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (selectedTime == null) {
      return;
    }

    final String hour =
        selectedTime.hour
            .toString()
            .padLeft(2, '0');

    final String minute =
        selectedTime.minute
            .toString()
            .padLeft(2, '0');

    setState(() {
      controller.text = '$hour:$minute:00';
    });
  }

  Iterable<Map<String, dynamic>> searchStudents(
    TextEditingValue textEditingValue,
  ) {
    final String searchText =
        textEditingValue.text
            .trim()
            .toLowerCase();

    if (searchText.isEmpty) {
      return const Iterable<
          Map<String, dynamic>>.empty();
    }

    return students.where(
      (Map<String, dynamic> student) {
        final String name =
            student['full_name']
                    ?.toString()
                    .toLowerCase() ??
                '';

        final String email =
            student['email_address']
                    ?.toString()
                    .toLowerCase() ??
                '';

        return name.contains(searchText) ||
            email.contains(searchText);
      },
    );
  }

  Future<void> saveBooking() async {
    final bool valid =
        formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    if (selectedStudentId == null) {
      showMessage(
        'Please select a student from the suggestion list.',
        Colors.red,
      );
      return;
    }

    if (selectedInstrumentId == null) {
      showMessage(
        'Please select an instrument.',
        Colors.red,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final existing = widget.booking;
      final result = existing == null
      ? await BookingService.addBooking(
        studentId: selectedStudentId!,
        instrumentId: selectedInstrumentId!,
        usageDate: usageDateController.text,
        StartTime: startTimeController.text,
        EndTime: endTimeController.text,
      )
      : await BookingService.updateBooking(
        bookingId: existing['id']?.toString() ?? '',
        studentId: selectedStudentId!,
        instrumentId: selectedInstrumentId!,
        usageDate: usageDateController.text,
        StartTime: startTimeController.text,
        EndTime: endTimeController.text,
      );

      if (!mounted) {
        return;
      }

      showMessage(
        result['message']?.toString() ??
            'Booking successfully added.',
        Colors.green,
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage(
        error.toString().replaceFirst(
              'Exception: ',
              '',
            ),
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(
    String message,
    Color backgroundColor,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Widget buildStudentAutocomplete() {
    return Autocomplete<Map<String, dynamic>>(
      displayStringForOption:
          (Map<String, dynamic> student) {
        return student['full_name']
                ?.toString() ??
            '';
      },
      optionsBuilder: searchStudents,
      onSelected:
          (Map<String, dynamic> student) {
        setState(() {
          selectedStudentId =
              student['id']?.toString();

          selectedStudentName =
              student['full_name']?.toString();
        });
      },
      optionsViewBuilder: (
        BuildContext context,
        AutocompleteOnSelected<
                Map<String, dynamic>>
            onSelected,
        Iterable<Map<String, dynamic>>
            options,
      ) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius:
                BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 450,
                maxHeight: 220,
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (
                  BuildContext context,
                  int index,
                ) {
                  final Map<String, dynamic>
                      student =
                      options.elementAt(index);

                  final String name =
                      student['full_name']
                              ?.toString() ??
                          '';

                  final String email =
                      student['email_address']
                              ?.toString() ??
                          '';

                  return ListTile(
                    leading: const CircleAvatar(
                      backgroundColor:
                          Color(0xFFE8EAF6),
                      child: Icon(
                        Icons.person,
                        color: Colors.indigo,
                      ),
                    ),
                    title: Text(name),
                    subtitle: email.isEmpty
                        ? null
                        : Text(email),
                    onTap: () {
                      onSelected(student);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
      fieldViewBuilder: (
        BuildContext context,
        TextEditingController
            textEditingController,
        FocusNode focusNode,
        VoidCallback onFieldSubmitted,
      ) {
        return TextFormField(
          controller: textEditingController,
          focusNode: focusNode,
          enabled: !isSaving,
          decoration: const InputDecoration(
            labelText: 'Student Name *',
            hintText:
                'Type student name or email',
            border: OutlineInputBorder(),
          ),
          onChanged: (String value) {
            if (value.trim() !=
                selectedStudentName) {
              selectedStudentId = null;
              selectedStudentName = null;
            }
          },
          validator: (String? value) {
            if (value == null ||
                value.trim().isEmpty) {
              return 'Please enter student name.';
            }

            if (selectedStudentId == null) {
              return 'Please select a student from the list.';
            }

            return null;
          },
        );
      },
    );
  }

  Widget buildLoadingContent() {
    return const SizedBox(
      height: 220,
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.indigo,
            ),
            SizedBox(height: 15),
            Text(
              'Loading students and instruments...',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildErrorContent() {
    return SizedBox(
      height: 220,
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 10),
            Text(
              loadingError,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadData,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyDataContent() {
    String message;

    if (students.isEmpty &&
        instruments.isEmpty) {
      message =
          'Please add at least one student and one instrument before creating a booking.';
    } else if (students.isEmpty) {
      message =
          'Please add at least one student before creating a booking.';
    } else {
      message =
          'Please add at least one instrument before creating a booking.';
    }

    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber,
              size: 60,
              color: Colors.orange,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBookingForm() {
    return SingleChildScrollView(
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildStudentAutocomplete(),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              value: selectedInstrumentId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Instrument *',
                border: OutlineInputBorder(),
              ),
              hint: const Text(
                'Select instrument',
              ),
              items: instruments.map(
                (
                  Map<String, dynamic>
                      instrument,
                ) {
                  final String id =
                      instrument['id']
                              ?.toString() ??
                          '';

                  final String acronym =
                      instrument['acronym']
                              ?.toString() ??
                          '';

                  final String name =
                      instrument[
                                  'instrument_name']
                              ?.toString() ??
                          '';

                  return DropdownMenuItem<String>(
                    value: id,
                    child: Text(
                      '$acronym - $name',
                      overflow:
                          TextOverflow.ellipsis,
                    ),
                  );
                },
              ).toList(),
              onChanged: isSaving
                  ? null
                  : (String? value) {
                      setState(() {
                        selectedInstrumentId =
                            value;
                      });
                    },
              validator: (String? value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please select an instrument.';
                }

                return null;
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              controller: usageDateController,
              readOnly: true,
              enabled: !isSaving,
              onTap: selectDate,
              decoration: const InputDecoration(
                labelText: 'Usage Date *',
                hintText: 'YYYY-MM-DD',
                prefixIcon: Icon(
                  Icons.calendar_today,
                ),
                suffixIcon: Icon(
                  Icons.arrow_drop_down,
                ),
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please select usage date.';
                }

                return null;
              },
            ),

            const SizedBox(height: 15),
            TextFormField(
              controller: startTimeController,
              readOnly: true,
              enabled: !isSaving,
              onTap: () {
                selectTime(startTimeController);
              },
              decoration: const InputDecoration(
                labelText: 'Scheduled Start Time *',
                hintText: 'HH:MM',
                suffixIcon: Icon(
                  Icons.arrow_drop_down,
                ),
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please select scheduled start time.';
                }

                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: endTimeController,
              readOnly: true,
              enabled: !isSaving,
              onTap: () {
                selectTime(endTimeController);
              },
              decoration: const InputDecoration(
                labelText: 'Scheduled End Time *',
                hintText: 'HH:MM',
                suffixIcon: Icon(
                  Icons.arrow_drop_down,
                ),
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please select scheduled end time.';
                }

                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    usageDateController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool noData =
        students.isEmpty ||
        instruments.isEmpty;

    return PopScope(
      canPop: !isSaving,
      child: AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.calendar_month,
              color: Colors.indigo,
            ),
            SizedBox(width: 10),
            Text(
              'Add Booking',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 550,
          child: isLoading
              ? buildLoadingContent()
              : loadingError.isNotEmpty
                  ? buildErrorContent()
                  : noData
                      ? buildEmptyDataContent()
                      : buildBookingForm(),
        ),
        actions: [
          TextButton(
            onPressed: isSaving
                ? null
                : () {
                    Navigator.pop(
                      context,
                      false,
                    );
                  },
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: isLoading ||
                    isSaving ||
                    noData ||
                    loadingError.isNotEmpty
                ? null
                : saveBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.indigo,
              foregroundColor:
                  Colors.white,
            ),
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(
              isSaving
                  ? 'Saving...'
                  : 'Save Booking',
            ),
          ),
        ],
      ),
    );
  }
}