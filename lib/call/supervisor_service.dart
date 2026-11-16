import 'dart:convert';

import 'package:http/http.dart' as http;

class SupervisorService {

  static const String baseUrl = 'https://patent-syracuse-highlight-positions.trycloudflare.com';

  static Future<List<Map<String, dynamic>>> getSupervisors() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_supervisor.php'),
        headers: {'Accept': 'application/json'},
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to retrieve supervisors.',
        );
      }

      final dynamic data = decodedResponse['data'];

      if (data == null) {
        return <Map<String, dynamic>>[];
      }

      if (data is! List) {
        throw Exception('Invalid supervisor data received.');
      }

      return data.map<Map<String, dynamic>>((dynamic item) {
        final Map<String, dynamic> supervisor = Map<String, dynamic>.from(
          item as Map,
        );

        return <String, dynamic>{
          'id': supervisor['id']?.toString() ?? '',
          'title': supervisor['title']?.toString() ?? '',
          'supervisor_name': supervisor['supervisor_name']?.toString() ?? '',
          'department_id': supervisor['department_id']?.toString() ?? '',
          'department_name': supervisor['department_name']?.toString() ?? '',
          'created_at': supervisor['created_at']?.toString() ?? '',
        };
      }).toList();
    } on FormatException {
      throw Exception('Invalid JSON from get_supervisors.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }

  static Future<Map<String, dynamic>> addSupervisor({
    required String title,
    required String fullName,
    String department = '',
  }) async {
    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/add_supervisor.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'title': title.trim(),
          'supervisor_name': fullName.trim(),
          'department_id': department.trim(),
        }),
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to save supervisor.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
            'Supervisor successfully added.',
        'id': decodedResponse['id']?.toString() ?? '',
      };
    } on FormatException {
      throw Exception('Invalid JSON from add_supervisor.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }

    static Future<Map<String, dynamic>> updateSupervisor({
    required String id,
    required String title,
    required String fullName,
    required String department,
  }) async {
    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/update_supervisor.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'id': id.trim(),
          'title': title.trim(),
          'supervisor_name': fullName.trim(),
          'department_id': department.trim(),
        }),
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to update supervisor.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
            'Supervisor successfully updated.',
        'id': decodedResponse['id']?.toString() ?? '',
      };
    } on FormatException {
      throw Exception('Invalid JSON from update_supervisor.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }

  static Future<void> deleteSupervisor({
    required String supervisorId,
  }) async {
    final int? parsedsupervisorId = int.tryParse(supervisorId.trim());

    if (parsedsupervisorId == null || parsedsupervisorId <= 0) {
      throw Exception('A valid info is required.');
    }

    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/delete_supervisor.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(<String, int>{
          'supervisor_id': parsedsupervisorId,
        }),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from delete_supervisor.php. '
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

  static String _cleanErrorMessage(
    Object error,
  ) {
    return error
        .toString()
        .replaceFirst(
          'Exception: ',
          '',
        );
  }

  static String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  static Future<List<Map<String, dynamic>>> getDepartments() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_department.php'),
        headers: {'Accept': 'application/json'},
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to retrieve departments.',
        );
      }

      final dynamic data = decodedResponse['data'];
      if (data is! List) {
        throw Exception('Invalid department data received.');
      }

      return data.map<Map<String, dynamic>>((dynamic item) {
        final Map<String, dynamic> department = Map<String, dynamic>.from(
          item as Map,
        );

        return <String, dynamic>{
          'id': department['id']?.toString() ?? '',
          'name': department['name']?.toString() ?? '',
        };
      }).toList();
    } on FormatException {
      throw Exception('Invalid JSON from get_department.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }
}
