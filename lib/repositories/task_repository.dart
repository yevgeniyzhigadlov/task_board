import 'package:dio/dio.dart';
import '../models/task.dart';

class TaskRepository {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  final String _baseUrl = 'https://api.dev.kpi-drive.ru/_api/indicators';
  final String _token = '5c3964b8e3ee4755f2cc0febb851e2f8';

  void _validateResponse(Response response) {
    if (response.statusCode != 200) {
      throw Exception('Ошибка запроса: ${response.statusCode}');
    }

    final messages = response.data['MESSAGES'];
    if (messages != null && messages['error'] != null) {
      final dynamic error = messages['error'];
      final String errorMessage = error is List
          ? error.join(', ')
          : error.toString();
      throw Exception(errorMessage);
    }
  }

  Future<List<Task>> getTasks() async {
    try {
      final formData = FormData.fromMap({
        'period_start': '2026-04-01',
        'period_end': '2026-04-30',
        'period_key': 'month',
        'requested_mo_id': '42',
        'behaviour_key': 'task,kpi_task',
        'with_result': 'false',
        'response_fields': 'name,indicator_to_mo_id,parent_id,order',
        'auth_user_id': '40',
      });

      final response = await _dio.post(
        '$_baseUrl/get_mo_indicators',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $_token', 'Accept': '*/*'},
          contentType: 'multipart/form-data',
        ),
      );

      _validateResponse(response);

      final List<dynamic> rows = response.data['DATA']['rows'] ?? [];
      return rows
          .map((json) => Task.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching tasks: $e');
      rethrow;
    }
  }

  Future<void> saveTaskField({
    required int taskMoId,
    required String fieldName,
    required dynamic fieldValue,
  }) async {
    try {
      final formData = FormData.fromMap({
        'period_start': '2026-04-01',
        'period_end': '2026-04-30',
        'period_key': 'month',
        'indicator_to_mo_id': taskMoId.toString(),
        'field_name': fieldName,
        'field_value': fieldValue.toString(),
        'auth_user_id': '40',
      });

      final response = await _dio.post(
        '$_baseUrl/save_indicator_instance_field',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $_token'},
          contentType: 'multipart/form-data',
        ),
      );

      _validateResponse(response);

      print(
        'BoardBloc: Field $fieldName updated to $fieldValue for task $taskMoId',
      );
    } catch (e) {
      print('Error saving task field: $e');
      rethrow;
    }
  }
}
