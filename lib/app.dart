import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/repositories/auth_repository.dart';
import 'data/services/api_client.dart';
import 'data/services/auth_storage.dart';
import 'routing/app_router.dart';
import 'ui/core/themes/app_theme.dart';

class NoteiApp extends StatefulWidget {
  const NoteiApp({super.key});

  @override
  State<NoteiApp> createState() => _NoteiAppState();
}

class _NoteiAppState extends State<NoteiApp> {
  late final AuthStorage _authStorage;
  late final ApiClient _apiClient;
  late final AuthRepository _authRepository;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authStorage = AuthStorage();
    _apiClient = ApiClient(authStorage: _authStorage);
    _authRepository = AuthRepository(
      apiClient: _apiClient,
      authStorage: _authStorage,
    );
    _router = createAppRouter(_authRepository);
    _authRepository.bootstrap();
  }

  @override
  void dispose() {
    _authRepository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthStorage>.value(value: _authStorage),
        Provider<ApiClient>.value(value: _apiClient),
        ChangeNotifierProvider<AuthRepository>.value(value: _authRepository),
      ],
      child: MaterialApp.router(
        title: 'Notei',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        routerConfig: _router,
      ),
    );
  }
}
