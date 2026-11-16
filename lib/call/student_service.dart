import 'dart:convert';

import 'package:http/http.dart' as http;

class StudentService {

  static const String baseUrl =
      'https://patent-syracuse-highlight-positions.trycloudflare.com';

  static Future<List<Map<String, dynamic>>>
      getStudents() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_student.php'),
        headers: {
          'Accept': 'application/json',
        },
      );

      final dynamic decodedResponse =
          jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception(
          'Invalid server response.',
        );
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to retrieve students.',
        );
      }

      final dynamic data = decodedResponse['data'];

      if (data == null) {
        return <Map<String, dynamic>>[];
      }

      if (data is! List) {
        throw Exception(
          'Invalid student data received.',
        );
      }

      return data.map<Map<String, dynamic>>(
        (dynamic item) {
          final Map<String, dynamic> student =
              Map<String, dynamic>.from(
            item as Map,
          );

          return <String, dynamic>{
            'id': student['id']?.toString() ?? '',
            'full_name': student['full_name']?.toString() ?? '',
            'department_id': student['department_id']?.toString() ?? '',
            'department_name': student['department_name']?.toString() ?? '',
            'email_address': student['email_address']?.toString() ?? '',
            'supervisor_id': student['supervisor_id']?.toString() ?? '',
            'supervisor_title': student['supervisor_title']?.toString() ?? '',
            'supervisor_name': student['supervisor_name']?.toString() ?? '',
            'created_at': student['created_at']?.toString() ?? '',
          };
        },
      ).toList();
    } on FormatException {
      throw Exception(
        'Invalid JSON from get_student.php.',
      );
    } on http.ClientException catch (error) {
      throw Exception(
        'Connection error: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        _cleanError(error),
      );
    }
  }

  static Future<Map<String, dynamic>> addStudent({
    required String fullName,
    required String emailAddress,
    String department = '',
    String supervisor = '',
  }) async {
    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/add_student.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'full_name': fullName.trim(),
          'department_id': department.trim(),
          'email_address': emailAddress.trim(),
          'supervisor_id': supervisor.trim(),
        }),
      );

      final dynamic decodedResponse =
          jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception(
          'Invalid server response.',
        );
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to save student.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
                'Student successfully added.',
        'id': decodedResponse['id']?.toString() ?? '',
      };
    } on FormatException {
      throw Exception(
        'Invalid JSON from add_student.php.',
      );
    } on http.ClientException catch (error) {
      throw Exception(
        'Connection error: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        _cleanError(error),
      );
    }
  }

  static String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '');
  }

  static Future<List<Map<String, dynamic>>> getDepartments() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_department.php'),
        headers: {
          'Accept': 'application/json',
        },
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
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
        final Map<String, dynamic> department =
            Map<String, dynamic>.from(item as Map);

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

static Future<Map<String, dynamic>> updateStudent({
    required String studentId,
    required String fullName,
    required String emailAddress,
    String department = '',
    String supervisor = '',
  }) async {
    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/update_student.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'id': studentId.trim(),
          'full_name': fullName.trim(),
          'department_id': department.trim(),
          'email_address': emailAddress.trim(),
          'supervisor_id': supervisor.trim(),
        }),
      );

      final dynamic decodedResponse =
          jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception(
          'Invalid server response.',
        );
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to update student.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
                'Student successfully updated.',
        'id': decodedResponse['id']?.toString() ?? '',
      };
    } on FormatException {
      throw Exception(
        'Invalid JSON from update_student.php.',
      );
    } on http.ClientException catch (error) {
      throw Exception(
        'Connection error: ${error.message}',
      );
    } catch (error) {
      throw Exception(
        _cleanError(error),
      );
    }
  }

  static Future<void> deleteStudent({
    required String studentId,
  }) async {
    final int? parsedstudentId = int.tryParse(studentId.trim());

    if (parsedstudentId == null || parsedstudentId <= 0) {
      throw Exception('A valid student is required.');
    }

    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/delete_student.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(<String, int>{
          'student_id': parsedstudentId,
        }),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from delete_student.php. '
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

  static Future<List<Map<String, dynamic>>> getSupervisors() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_supervisor.php'),
        headers: {
          'Accept': 'application/json',
        },
      );

      final dynamic decodedResponse = jsonDecode(response.body);

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 ||
          decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to retrieve supervisors.',
        );
      }

      final dynamic data = decodedResponse['data'];
      if (data is! List) {
        throw Exception('Invalid supervisor data received.');
      }

     return data.map<Map<String, dynamic>>((dynamic item) {
        final Map<String, dynamic> supervisor =
            Map<String, dynamic>.from(item as Map);

        return <String, dynamic>{
          'id': supervisor['id']?.toString() ?? '',
          'name': [
            supervisor['title']?.toString() ?? '',
            supervisor['supervisor_name']?.toString() ?? ''
          ].where((part) => part.isNotEmpty).join(' '),
        };
      }).toList();
    } on FormatException {
      throw Exception('Invalid JSON from get_supervisor.php.');
    } on http.ClientException catch (error) {
      throw Exception('Connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }
}