import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow_flutter/core/usecase/usecase.dart';
import 'package:focus_flow_flutter/features/auth/data/models/user_model.dart';
import 'package:focus_flow_flutter/features/auth/domain/usecases/user_google_sign_in.dart';
import 'package:focus_flow_flutter/features/auth/domain/usecases/user_login.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final UserLogin _userLogin;
  final UserGoogleSignIn _userGoogleSignIn;

  AuthBloc({
    required UserLogin userLogin,
    required UserGoogleSignIn userGoogleSignIn,
  })  : _userLogin = userLogin,
        _userGoogleSignIn = userGoogleSignIn,
        super(AuthInitial()) {
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthGoogleSignInRequested>(_onAuthGoogleSignInRequested);
  }

  void _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final res = await _userLogin(
      UserLoginParams(
        email: event.email,
        password: event.password,
      ),
    );

    res.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  void _onAuthGoogleSignInRequested(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final res = await _userGoogleSignIn(NoParams());

    res.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }
}
