import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:focus_flow_flutter/core/errors/exceptions.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:focus_flow_flutter/features/auth/data/models/user_model.dart';
import 'package:focus_flow_flutter/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl(this.remoteDataSource, this.secureStorage);

  @override
  Future<Either<Failure, UserModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final authResponse = await remoteDataSource.login(
        email: email,
        password: password,
      );

      await secureStorage.write(
        key: 'auth_token',
        value: authResponse.accessToken,
      );
      
      return Right(authResponse.toUser());
    } on ServerException catch (e) {
      return Left(Failure(e.message));
    }
  }

  @override
  Future<Either<Failure, UserModel>> googleSignIn({
    required String idToken,
  }) async {
    try {
      final authResponse = await remoteDataSource.googleSignIn(
        idToken: idToken,
      );

      await secureStorage.write(
        key: 'auth_token',
        value: authResponse.accessToken,
      );

      return Right(authResponse.toUser());
    } on ServerException catch (e) {
      return Left(Failure(e.message));
    }
  }
}
