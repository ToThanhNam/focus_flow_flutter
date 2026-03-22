import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:focus_flow_flutter/core/errors/failures.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/auth/data/models/user_model.dart';
import 'package:focus_flow_flutter/features/auth/domain/repositories/auth_repository.dart';

class UserGoogleSignIn implements UseCase<UserModel, NoParams> {
  final AuthRepository authRepository;
  final GoogleSignIn googleSignIn;

  UserGoogleSignIn(this.authRepository, this.googleSignIn);

  @override
  Future<Either<Failure, UserModel>> call(NoParams params) async {
    try {
      final account = await googleSignIn.signIn();
      if (account == null) {
        return Left(Failure('Google sign-in was cancelled'));
      }

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        return Left(Failure('Failed to get Google ID token'));
      }

      return await authRepository.googleSignIn(idToken: idToken);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }
}
