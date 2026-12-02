import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:msd/core/routing/router.dart';
import 'package:msd/features/auth/bloc/auth_bloc.dart';
import 'features/auth/model/repositories/auth_repository_impl.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  MaterialTheme? _materialTheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _materialTheme = MaterialTheme(Theme.of(context).textTheme);
  }

  @override
  Widget build(BuildContext context) {
    final theme = _materialTheme ?? MaterialTheme(Theme.of(context).textTheme);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc(authRepository: AuthRepositoryImpl()),
        ),
      ],
      child: MaterialApp.router(
        title: 'MSD - MySpaDeal',
        theme: theme.light(),
        darkTheme: theme.dark(),
        themeMode: ThemeMode.system,
        routerConfig: AppRoutes.routes,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
