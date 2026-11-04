import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lims/forms/frminstrument.dart';

void main() {
  testWidgets('edit form is prefilled with instrument data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FrmInstrument(
            instrument: {
              'id': '12',
              'acronym': 'SEM',
              'instrument_name': 'Scanning Electron Microscope',
              'model': 'JSM-IT200',
              'manufacturer': 'JEOL',
              'svc_contract': 'Active',
              'pm_date': '2026-10-15',
              'rate': '150.00',
            },
          ),
        ),
      ),
    );

    final fields = tester.widgetList<TextFormField>(find.byType(TextFormField));

    expect(fields.map((field) => field.controller!.text).toList(), [
      'SEM',
      'Scanning Electron Microscope',
      'JSM-IT200',
      'JEOL',
      '2026-10-15',
      '150.00',
    ]);
    expect(find.text('Edit Instrument'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  });
}
