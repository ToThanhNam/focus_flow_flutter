import 'dart:io';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:focus_flow_flutter/features/focus_mode/data/datasources/focus_session_local_data_source.dart';
import 'package:focus_flow_flutter/features/focus_mode/data/datasources/focus_session_remote_data_source.dart';
import 'package:focus_flow_flutter/features/focus_mode/data/models/focus_session_local_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/task_local_model.dart';
import 'package:focus_flow_flutter/features/task/data/models/subtask_local_model.dart';
import 'package:focus_flow_flutter/features/focus_mode/data/repositories/focus_session_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:focus_flow_flutter/core/network/auth_interceptor.dart';
import 'package:focus_flow_flutter/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:focus_flow_flutter/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:focus_flow_flutter/features/auth/domain/repositories/auth_repository.dart';
import 'package:focus_flow_flutter/features/auth/domain/usecases/user_google_sign_in.dart';
import 'package:focus_flow_flutter/features/auth/domain/usecases/user_login.dart';
import 'package:focus_flow_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_local_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/datasources/task_remote_data_source.dart';
import 'package:focus_flow_flutter/features/task/data/services/task_sync_service.dart';
import 'package:focus_flow_flutter/features/task/data/repositories/task_repository_impl.dart';
import 'package:focus_flow_flutter/features/task/domain/repositories/task_repository.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/create_task.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/delete_task.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/get_tasks.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/toggle_subtask.dart';
import 'package:focus_flow_flutter/features/task/domain/usecases/update_task.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_bloc.dart';
import 'package:get_it/get_it.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  // ─── Core (must register first) ──────────────────────────────
  serviceLocator.registerLazySingleton(() => const FlutterSecureStorage());

  serviceLocator.registerLazySingleton(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: kIsWeb
            ? 'http://localhost:8080'
            : (Platform.isAndroid
                ? 'http://10.0.2.2:8080'
                : 'http://localhost:8080'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    // Attach auth interceptor so every request carries the JWT
    dio.interceptors.add(AuthInterceptor(serviceLocator()));
    return dio;
  });

  // Google Sign-In
  serviceLocator.registerLazySingleton(
    () => GoogleSignIn(
      clientId: Platform.isIOS
          ? '92054831729-mfdm8st8uieacnojptnbrr8d24nt5nnd.apps.googleusercontent.com'
          : null,
      serverClientId:
          '92054831729-crerr7ir735aohkne101u8hbi9nne22k.apps.googleusercontent.com',
    ),
  );

  // ─── Features ────────────────────────────────────────────────
  await _initIsar();
  _initAuth();
  _initTask();
  _initFocusMode();
}

void _initAuth() {
  serviceLocator
    ..registerFactory<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        serviceLocator(),
      ),
    )
    ..registerFactory<AuthRepository>(
      () => AuthRepositoryImpl(
        serviceLocator(),
        serviceLocator(),
      ),
    )
    ..registerFactory(
      () => UserLogin(
        serviceLocator(),
      ),
    )
    ..registerFactory(
      () => UserGoogleSignIn(
        serviceLocator(),
        serviceLocator(),
      ),
    )
    ..registerLazySingleton(
      () => AuthBloc(
        userLogin: serviceLocator(),
        userGoogleSignIn: serviceLocator(),
      ),
    );
}

void _initTask() {
  serviceLocator
    ..registerFactory<TaskLocalDataSource>(
      () => TaskLocalDataSourceImpl(
        serviceLocator(),
      ),
    )
    ..registerFactory<TaskRemoteDataSource>(
      () => TaskRemoteDataSourceImpl(
        serviceLocator(),
      ),
    )
    ..registerFactory<TaskSyncService>(
      () => TaskSyncService(
        localDataSource: serviceLocator(),
        remoteDataSource: serviceLocator(),
      ),
    )
    ..registerFactory<TaskRepository>(
      () => TaskRepositoryImpl(
        localDataSource: serviceLocator(),
        remoteDataSource: serviceLocator(),
      ),
    )
    ..registerFactory(() => GetTasks(serviceLocator()))
    ..registerFactory(() => CreateTask(serviceLocator()))
    ..registerFactory(() => UpdateTask(serviceLocator()))
    ..registerFactory(() => DeleteTask(serviceLocator()))
    ..registerFactory(() => ToggleSubtask(serviceLocator()))
    ..registerLazySingleton(
      () => TaskBloc(
        getTasks: serviceLocator(),
        createTask: serviceLocator(),
        updateTask: serviceLocator(),
        deleteTask: serviceLocator(),
        toggleSubtask: serviceLocator(),
        localDataSource: serviceLocator(),
        taskRepository: serviceLocator(),
      ),
    );
}

Future<void> _initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [FocusSessionLocalSchema, TaskLocalSchema, SubtaskLocalSchema],
    directory: dir.path,
  );
  serviceLocator.registerSingleton<Isar>(isar);
}

void _initFocusMode() {
  serviceLocator
    ..registerFactory<FocusSessionLocalDataSource>(
      () => FocusSessionLocalDataSourceImpl(serviceLocator()),
    )
    ..registerFactory<FocusSessionRemoteDataSource>(
      () => FocusSessionRemoteDataSourceImpl(serviceLocator()),
    )
    ..registerFactory<FocusSessionRepository>(
      () => FocusSessionRepository(
        localDataSource: serviceLocator(),
        remoteDataSource: serviceLocator(),
      ),
    );
}
