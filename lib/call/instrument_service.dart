import 'dart:convert';

import 'package:http/http.dart' as http;

class InstrumentService {

  static const String baseUrl = 'https://patent-syracuse-highlight-positions.trycloudflare.com';

  // Ambil semua instrument daripada MySQL
  static Future<List<Map<String, dynamic>>> getInstruments() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_instrument.php'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }

      final dynamic decodedData = jsonDecode(response.body);

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Invalid response from get_instrument.php.');
      }

      if (decodedData['success'] != true) {
        throw Exception(
          decodedData['message']?.toString() ??
              'Failed to retrieve instruments.',
        );
      }

      final dynamic instrumentData = decodedData['data'];

      if (instrumentData == null) {
        return <Map<String, dynamic>>[];
      }

      if (instrumentData is! List) {
        throw Exception('Invalid instrument data received from server.');
      }

      return instrumentData.map<Map<String, dynamic>>((dynamic item) {
        if (item is! Map) {
          throw Exception('Invalid instrument record received from server.');
        }

        final Map<String, dynamic> instrument = Map<String, dynamic>.from(item);

        return <String, dynamic>{
          'id': instrument['id']?.toString() ?? '',
          'acronym': instrument['acronym']?.toString() ?? '',
          'instrument_name': instrument['instrument_name']?.toString() ?? '',
          'model': instrument['model']?.toString() ?? '',
          'manufacturer': instrument['manufacturer']?.toString() ?? '',
          'svc_contract': instrument['svc_contract']?.toString() ?? '',
          'pm_date': instrument['pm_date']?.toString() ?? '',
          'rate': instrument['rate']?.toString() ?? '',
          'duration_per_sample':
              instrument['duration_per_sample']?.toString() ?? '1.00',
          'created_at': instrument['created_at']?.toString() ?? '',
        };
      }).toList();
    } on FormatException {
      throw Exception('Invalid JSON response from get_instrument.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanErrorMessage(error));
    }
  }

  // Tambah instrument baharu ke MySQL
  static Future<Map<String, dynamic>> addInstrument({
    required String acronym,
    required String instrumentName,
    String model = '',
    String manufacturer = '',
    String serviceContract = '',
    String pmDate = '',
    String rate = '',
  }) async {
    try {
      final Map<String, dynamic> requestData = <String, dynamic>{
        'acronym': acronym.trim(),
        'instrument_name': instrumentName.trim(),
        'model': model.trim(),
        'manufacturer': manufacturer.trim(),
        'svc_contract': serviceContract.trim(),
        'pm_date': pmDate.trim(),
        'rate': rate.trim(),
      };

      final http.Response response = await http.post(
        Uri.parse('$baseUrl/add_instrument.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      dynamic decodedData;

      try {
        decodedData = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from add_instrument.php. '
          'Server response: ${response.body}',
        );
      }

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Invalid response from add_instrument.php.');
      }

      if (response.statusCode != 200 || decodedData['success'] != true) {
        throw Exception(
          decodedData['message']?.toString() ?? 'Failed to save instrument.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedData['message']?.toString() ??
            'Instrument successfully added.',
        'id': decodedData['id']?.toString() ?? '',
        'acronym': acronym.trim(),
        'instrument_name': instrumentName.trim(),
        'model': model.trim(),
        'manufacturer': manufacturer.trim(),
        'svc_contract': serviceContract.trim(),
        'pm_date': pmDate.trim(),
        'rate': rate.trim(),
      };
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanErrorMessage(error));
    }
  }

  static Future<Map<String, dynamic>> updateInstrument({
    required String instrumentId,
    required String acronym,
    required String instrumentName,
    String model = '',
    String manufacturer = '',
    String serviceContract = '',
    String pmDate = '',
    String rate = '',
  }) async {
    try {
      final Map<String, dynamic> requestData = <String, dynamic>{
        'id': instrumentId.trim(),
        'acronym': acronym.trim(),
        'instrument_name': instrumentName.trim(),
        'model': model.trim(),
        'manufacturer': manufacturer.trim(),
        'svc_contract': serviceContract.trim(),
        'pm_date': pmDate.trim(),
        'rate': rate.trim(),
      };

      final http.Response response = await http.post(
        Uri.parse('$baseUrl/update_instrument.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      dynamic decodedData;

      try {
        decodedData = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from update_instrument.php. '
          'Server response: ${response.body}',
        );
      }

      if (decodedData is! Map<String, dynamic>) {
        throw Exception('Invalid response from update_instrument.php.');
      }

      if (response.statusCode != 200 || decodedData['success'] != true) {
        throw Exception(
          decodedData['message']?.toString() ?? 'Failed to update instrument.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedData['message']?.toString() ??
            'Instrument successfully updated.',
        'id': decodedData['id']?.toString() ?? '',
        'acronym': acronym.trim(),
        'instrument_name': instrumentName.trim(),
        'model': model.trim(),
        'manufacturer': manufacturer.trim(),
        'svc_contract': serviceContract.trim(),
        'pm_date': pmDate.trim(),
        'rate': rate.trim(),
      };
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanErrorMessage(error));
    }
  }

  static Future<void> deleteInstrument({
    required String instrumentId,
  }) async {
    final int? parsedinstrumentId = int.tryParse(instrumentId.trim());

    if (parsedinstrumentId == null || parsedinstrumentId <= 0) {
      throw Exception('A valid instrument is required.');
    }

    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/delete_instrument.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(<String, int>{
          'instrument_id': parsedinstrumentId,
        }),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from delete_instrument.php. '
          'Response: ${response.body}',
        );
      }

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception(
          'Invalid response received from the server.',
        );
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to delete.',
        );
      }
    } on http.ClientException catch (error) {
      throw Exception(
        'Connection error: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        _cleanErrorMessage(error),
      );
    }
  }

  // Buang perkataan "Exception:" daripada mesej error
  static String _cleanErrorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
