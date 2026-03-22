import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:focus_flow_flutter/core/theme/app_theme.dart';
import 'package:focus_flow_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:focus_flow_flutter/features/auth/presentation/screens/login_screen.dart';
import 'package:focus_flow_flutter/features/task/presentation/bloc/task_bloc.dart';
import 'package:focus_flow_flutter/init_dependencies.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => serviceLocator<AuthBloc>(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<TaskBloc>(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZenFocus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkThemeMode,
      home: const LoginScreen(),
    );
  }
}
