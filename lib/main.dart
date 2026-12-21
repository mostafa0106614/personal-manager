import 'package:flutter/material.dart';
import 'package:test1/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test1/router/app_router.dart';
import 'package:test1/providers/auth_provider.dart';
import 'package:test1/core/network/dio_client.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});
  @override
  ConsumerState<MyApp> createState() => _MyAppState();
  }

class _MyAppState extends ConsumerState<MyApp>{


  @override
  void initState() {
    super.initState();
    DioClient.initialize(
      onSessionExpired: (sessionId) {
        return ref.read(authProvider.notifier).expireSession(sessionId);
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_){
      if (!mounted) return;
      ref.read(authProvider.notifier).restoreSession();
    });
  }
@override
Widget build(BuildContext context ) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
