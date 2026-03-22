import 'package:dartz/dartz.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/features/auth/data/models/user_model.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, UserModel>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, UserModel>> googleSignIn({required String idToken});
}
