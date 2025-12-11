import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:streaming_app/src/core/config/app_config.dart';
import 'package:streaming_app/src/core/config/router.dart';
import 'package:streaming_app/src/core/config/theme.dart';
import 'package:streaming_app/src/core/di/dependency_injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection
  await DependencyInjection.init();
  
  // Initialize app configuration
  await AppConfig.init();
  
  runApp(const ProviderScope(child: StreamingApp()));
}

class StreamingApp extends ConsumerWidget {
  const StreamingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    
    return MaterialApp.router(
      title: 'StreamFusion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}