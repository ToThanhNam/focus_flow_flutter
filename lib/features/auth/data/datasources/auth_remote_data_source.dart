import 'package:dio/dio.dart';
import 'package:focus_flow_flutter/core/errors/exceptions.dart';
import 'package:focus_flow_flutter/features/auth/data/models/auth_response_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  });

  Future<AuthResponseModel> googleSignIn({required String idToken});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/api/v1/users/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ServerException(response.data['message']?.toString() ?? 'Login failed');
      }
    } on DioException catch (e) {
      final message = e.response?.data != null && e.response!.data is Map 
          ? (e.response!.data['message']?.toString() ?? e.message ?? 'Unknown Error')
          : e.message ?? 'Unknown Error';
          
      throw ServerException(message);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }

  @override
  Future<AuthResponseModel> googleSignIn({required String idToken}) async {
    try {
      final response = await dio.post(
        '/api/v1/users/auth/oauth2/google',
        data: {'idToken': idToken},
      );

      if (response.statusCode == 200) {
        return AuthResponseModel.fromJson(response.data);
      } else {
        throw ServerException(
            response.data['message']?.toString() ?? 'Google sign-in failed');
      }
    } on DioException catch (e) {
      final message = e.response?.data != null && e.response!.data is Map
          ? (e.response!.data['message']?.toString() ??
              e.message ??
              'Unknown Error')
          : e.message ?? 'Unknown Error';

      throw ServerException(message);
    } catch (e) {
      if (e is ServerException) rethrow;
      throw ServerException(e.toString());
    }
  }
}
