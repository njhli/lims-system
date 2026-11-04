import 'package:flutter/material.dart';

import '../call/instrument_service.dart';

class FrmInstrument extends StatefulWidget {
  const FrmInstrument({super.key, this.instrument});
  final Map<String, dynamic>? instrument;

  @override
  State<FrmInstrument> createState() => _FrmInstrumentState();
}

class _FrmInstrumentState extends State<FrmInstrument> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController acronymController = TextEditingController();

  final TextEditingController nameController = TextEditingController();

  final TextEditingController modelController = TextEditingController();

  final TextEditingController brandController = TextEditingController();

  final TextEditingController svcController = TextEditingController();

  final TextEditingController pmDateController = TextEditingController();

  final TextEditingController rateController = TextEditingController();

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final instrument = widget.instrument;
    if (instrument == null) {
      return;
    }

    acronymController.text = instrument['acronym']?.toString() ?? '';
    nameController.text = instrument['instrument_name']?.toString() ?? '';
    modelController.text = instrument['model']?.toString() ?? '';
    brandController.text = instrument['manufacturer']?.toString() ?? '';
    svcController.text = instrument['svc_contract']?.toString() ?? '';
    pmDateController.text = instrument['pm_date']?.toString() ?? '';
    rateController.text = instrument['rate']?.toString() ?? '';
  }

  Future<void> selectPmDate() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null) {
      return;
    }

    final String year = selectedDate.year.toString();

    final String month = selectedDate.month.toString().padLeft(2, '0');

    final String day = selectedDate.day.toString().padLeft(2, '0');

    pmDateController.text = '$year-$month-$day';
  }

  Future<void> saveInstrument() async {
    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final existing = widget.instrument;
      final result = existing == null
          ? await InstrumentService.addInstrument(
              acronym: acronymController.text,
              instrumentName: nameController.text,
              model: modelController.text,
              manufacturer: brandController.text,
              serviceContract: svcController.text,
              pmDate: pmDateController.text,
              rate: rateController.text,
            )
          : await InstrumentService.updateInstrument(
              instrumentId: existing['id']?.toString() ?? '',
              acronym: acronymController.text,
              instrumentName: nameController.text,
              model: modelController.text,
              manufacturer: brandController.text,
              serviceContract: svcController.text,
              pmDate: pmDateController.text,
              rate: rateController.text,
            );

      if (!mounted) {
        return;
      }

      final String successMessage =
          result['message']?.toString() ??
          (existing == null
              ? 'Instrument successfully added.'
              : 'Instrument successfully updated.');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(successMessage), backgroundColor: Colors.green),
      );

      // Tutup popup dan beri nilai true kepada
      // analytical_management.dart supaya table direfresh.
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      final String message = error.toString().replaceFirst('Exception: ', '');

      showErrorMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    acronymController.dispose();
    nameController.dispose();
    modelController.dispose();
    brandController.dispose();
    svcController.dispose();
    pmDateController.dispose();
    rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isSaving,
      child: AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.science, color: Colors.indigo),
            const SizedBox(width: 10),
            Text(
              widget.instrument == null ? 'Add Instrument' : 'Edit Instrument',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: acronymController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Acronym *',
                      hintText: 'Example: SEM',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Acronym is required.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Instrument Full Name *',
                      hintText: 'Example: Scanning Electron Microscope',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Instrument full name is required.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: modelController,
                    decoration: const InputDecoration(
                      labelText: 'Model',
                      hintText: 'Example: JSM-IT200',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: brandController,
                    decoration: const InputDecoration(
                      labelText: 'Manufacturer / Brand',
                      hintText: 'Example: JEOL',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  DropdownButtonFormField<String>(
                    value: svcController.text.isEmpty
                        ? null
                        : svcController.text,
                    decoration: const InputDecoration(
                      labelText: 'Service Contract',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Select service contract status'),
                    items: const [
                      DropdownMenuItem<String>(
                        value: 'Active',
                        child: Text('Active'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'Expired',
                        child: Text('Expired'),
                      ),
                      DropdownMenuItem<String>(
                        value: 'Not Applicable',
                        child: Text('Not Applicable'),
                      ),
                    ],
                    onChanged: isSaving
                        ? null
                        : (String? value) {
                            svcController.text = value ?? '';
                          },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: pmDateController,
                    readOnly: true,
                    onTap: isSaving ? null : selectPmDate,
                    decoration: InputDecoration(
                      labelText: 'PM Date',
                      hintText: 'YYYY-MM-DD',
                      suffixIcon: pmDateController.text.isEmpty
                          ? const Icon(Icons.arrow_drop_down)
                          : IconButton(
                              tooltip: 'Clear date',
                              onPressed: isSaving
                                  ? null
                                  : () {
                                      setState(() {
                                        pmDateController.clear();
                                      });
                                    },
                              icon: const Icon(Icons.clear),
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: rateController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Rate',
                      hintText: 'Example: 150.00',
                      prefixText: 'RM ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }

                      final double? rate = double.tryParse(value.trim());

                      if (rate == null) {
                        return 'Enter a valid rate, for example 150.00.';
                      }

                      if (rate < 0) {
                        return 'Rate cannot be negative.';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSaving
                ? null
                : () {
                    Navigator.pop(context, false);
                  },
            child: const Text('Cancel'),
          ),

          ElevatedButton.icon(
            onPressed: isSaving ? null : saveInstrument,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(
              isSaving
                  ? 'Saving...'
                  : widget.instrument == null
                  ? 'Save'
                  : 'Update',
            ),
          ),
        ],
      ),
    );
  }
}
