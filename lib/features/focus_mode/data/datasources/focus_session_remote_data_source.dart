import 'package:dio/dio.dart';

/// Data source for backend focus session API calls.
abstract class FocusSessionRemoteDataSource {
  /// POST /api/v1/focus-sessions/start
  /// Returns the response map including 'id' (backend session ID).
  Future<Map<String, dynamic>> startSession({int? taskId});

  /// POST /api/v1/focus-sessions/{id}/end
  Future<void> endSession(int sessionId);

  /// GET /api/v1/focus-sessions/today/minutes
  Future<int> getTodayFocusMinutes();
}

class FocusSessionRemoteDataSourceImpl implements FocusSessionRemoteDataSource {
  final Dio _dio;

  FocusSessionRemoteDataSourceImpl(this._dio);

  @override
  Future<Map<String, dynamic>> startSession({int? taskId}) async {
    final response = await _dio.post(
      '/api/v1/focus-sessions/start',
      data: taskId != null ? {'taskId': taskId} : null,
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> endSession(int sessionId) async {
    await _dio.post('/api/v1/focus-sessions/$sessionId/end');
  }

  @override
  Future<int> getTodayFocusMinutes() async {
    final response = await _dio.get('/api/v1/focus-sessions/today/minutes');
    return response.data as int;
  }
}
