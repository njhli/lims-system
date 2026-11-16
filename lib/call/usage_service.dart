import 'dart:convert';
import 'package:http/http.dart' as http;

class UsageService {

  static const String baseUrl =
      'https://patent-syracuse-highlight-positions.trycloudflare.com';


  static Future<List<Map<String, dynamic>>> 
      getUsageRecords() async {
    try {
      final http.Response response = await http.get(Uri.parse('$baseUrl/get_usage_record.php',),
      headers: {
        'Accept': 'application/json',},
      );
      final Map<String, dynamic> result = _readResponse(response, 'get_usage_record.php',);
      if (response.statusCode != 200 || result['success'] != true){
        throw Exception(result['message']?.toString()??
        'unable to retrieve usage records',);
      }
      final dynamic data = result['data'];
      if (data == null){
        return[];
      }
      if (data is! List){
        throw Exception('invalid usage record data',);
      }
      return data.map<Map<String, dynamic>>(
        (dynamic item) {
          return Map<String, dynamic>.from(item as Map,);
        },
      ).toList();
    } on http.ClientException catch (error) {
      throw Exception('connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }
  
  static Future<Map<String, dynamic>> startUsage(
    {
      required String bookingId, String remarks = '',
    }
  ) async {
    if (bookingId.trim().isEmpty){
      throw Exception('Booking ID is required.',);
    }
    try{
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/start_usage.php',),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'booking_id': bookingId.trim(),
          'remarks': remarks.trim(),
        }),
      );

      final Map<String, dynamic> result =
      _readResponse(
        response, 'start_usage.php',
      );
      if (response.statusCode != 200 || result['success'] != true){
        throw Exception(result['message']?.toString()??'unable to start usage.',);
      }
      return result;
    } on http.ClientException catch (error){
      throw Exception('connection error: ${error.message}',);
    } catch (error){
      throw Exception(_cleanError(error),);
    }
  }

  static Future<Map<String, dynamic>> completeUsage({
    required String bookingId, String remarks = '',
  }) async {
    if (bookingId.trim().isEmpty) {
      throw Exception('booking id is required');
    }
    try {
      final http.Response response = await http.post(
        Uri.parse('$baseUrl/complete_usage.php'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'booking_id': bookingId.trim(),
          'remarks': remarks.trim(),
        }),
      );

      final Map<String, dynamic> result =
          _readResponse(response, 'complete_usage.php');

      if (response.statusCode != 200 || result['success'] != true) {
        throw Exception(
          result['message']?.toString() ?? 'unable to complete usage.',
        );
      }
      return result;
    } on http.ClientException catch (error) {
      throw Exception('connection error: ${error.message}');
    } catch (error) {
      throw Exception(_cleanError(error));
    }
  }

  static Map<String, dynamic> _readResponse(
    http.Response response, String apiName,
  ){
    if (response.body.trim().isEmpty){
      throw Exception('empty response from $apiName.',);
    } try{
      final dynamic decodedData = jsonDecode(response.body);
      if (decodedData is! Map){
        throw Exception('invalid response from $apiName.',);
      }
      return Map<String, dynamic>.from(decodedData,);
    } on FormatException {
      throw Exception(
        'invalid json from $apiName'
        'REsponse: ${response.body}',);
    }
  }
  static String _cleanError(Object error){
    return error.toString() .replaceFirst('Exception:', '',);
  }
}