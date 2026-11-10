import 'dart:convert';

import 'package:http/http.dart' as http;

class BookingService {
  static const String baseUrl =
      'http://localhost/instrument_api';

  static Future<List<Map<String, dynamic>>> 
      getBookings() async {
    try {
      final http.Response response = await http.get(
        Uri.parse('$baseUrl/get_booking.php'),
        headers: {
          'Accept': 'application/json',
        },
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from get_booking.php. '
          'Response: ${response.body}',
        );
      }

      if (decodedResponse is! Map<String, dynamic>) {
        throw Exception(
          'Invalid response received from the server.',
        );
      }

      if (response.statusCode != 200) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Server error: ${response.statusCode}',
        );
      }

      if (decodedResponse['success'] != true) {
        throw Exception(
          decodedResponse['message']?.toString() ??
              'Unable to retrieve bookings.',
        );
      }

      final dynamic responseData = decodedResponse['data'];

      if (responseData == null) {
        return <Map<String, dynamic>>[];
      }

      if (responseData is! List) {
        throw Exception(
          'Invalid booking list received from the server.',
        );
      }

      final List<Map<String, dynamic>> bookings =
          <Map<String, dynamic>>[];

      for (final dynamic item in responseData) {
        if (item is! Map) {
          continue;
        }

        final Map<String, dynamic> booking =
            Map<String, dynamic>.from(item);

        bookings.add(
          <String, dynamic>{
            'id': booking['id']?.toString() ?? '',
            'student_id':booking['student_id']?.toString() ?? '',
            'student_name':booking['student_name']?.toString() ?? '',
            'student_email':booking['student_email']?.toString() ?? '',
            'instrument_id':booking['instrument_id']?.toString() ?? '',
            'instrument_acronym':booking['instrument_acronym']?.toString() ??'',
            'instrument_name':booking['instrument_name']?.toString() ?? '',
            'usage_date':booking['usage_date']?.toString() ?? '',
            'start_time':booking['start_time']?.toString() ??'',
            'end_time':booking['end_time']?.toString() ??'',
            'rate_per_hour':booking['rate_per_hour']?.toString() ??'0.00',
            'estimated_charge':booking['estimated_charge']?.toString() ?? '',
            'created_at':booking['created_at']?.toString() ?? '',
          },
        );
      }

      return bookings;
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

  static Future<Map<String, dynamic>> addBooking({
    required String studentId,
    required String instrumentId,
    required String usageDate,
    required String StartTime,
    required String EndTime,
  }) async {
    if (studentId.trim().isEmpty) {
      throw Exception(
        'Student is required.',
      );
    }

    if (instrumentId.trim().isEmpty) {
      throw Exception(
        'Instrument is required.',
      );
    }

    try {
      final Uri url = Uri.parse(
        '$baseUrl/add_booking.php',
      );

      final Map<String, dynamic> requestData =
          <String, dynamic>{
        'student_id': studentId.trim(),
        'instrument_id': instrumentId.trim(),
        'usage_date': usageDate.trim(),
        'start_time': StartTime.trim(),
        'end_time': EndTime.trim(),
      };

      final http.Response response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from add_booking.php. '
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
              'Unable to add booking.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
                'Booking successfully added.',
        'id': decodedResponse['id']?.toString() ?? '',
        'rate_per_hour':
            decodedResponse['rate_per_hour']?.toString() ??
                '0.00',
      };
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

  static Future<Map<String, dynamic>> updateBooking({
    required String bookingId,
    required String studentId,
    required String instrumentId,
    required String usageDate,
    required String StartTime,
    required String EndTime,
  }) async {
    if (studentId.trim().isEmpty) {
      throw Exception(
        'Student is required.',
      );
    }

    if (instrumentId.trim().isEmpty) {
      throw Exception(
        'Instrument is required.',
      );
    }

    try {
      final Uri url = Uri.parse(
        '$baseUrl/update_booking.php',
      );

      final Map<String, dynamic> requestData =
          <String, dynamic>{
        'booking_id': bookingId.trim(),
        'student_id': studentId.trim(),
        'instrument_id': instrumentId.trim(),
        'usage_date': usageDate.trim(),
        'start_time': StartTime.trim(),
        'end_time': EndTime.trim(),
      };

      final http.Response response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestData),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from update_booking.php. '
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
              'Unable to update booking.',
        );
      }

      return <String, dynamic>{
        'success': true,
        'message':
            decodedResponse['message']?.toString() ??
                'Booking successfully updated.',
        'id': decodedResponse['id']?.toString() ?? '',
        'rate_per_hour':
            decodedResponse['rate_per_hour']?.toString() ??
                '0.00',
      };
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

  static Future<void> deleteBooking({
    required String bookingId,
  }) async {
    final int? parsedBookingId = int.tryParse(bookingId.trim());

    if (parsedBookingId == null || parsedBookingId <= 0) {
      throw Exception('A valid booking is required.');
    }

    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/delete_booking.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(<String, int>{
          'booking_id': parsedBookingId,
        }),
      );

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'Invalid JSON response from delete_booking.php. '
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
              'Unable to delete booking.',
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
}