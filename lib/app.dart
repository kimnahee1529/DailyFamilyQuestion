import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/storage/local_storage.dart';

class DailyFamilyQuestionApp extends ConsumerWidget {
  const DailyFamilyQuestionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localStorageAsync = ref.watch(localStorageProvider);

    return localStorageAsync.when(
      data: (_) {
        final router = ref.watch(routerProvider);

        return MaterialApp.router(
          title: 'Daily Family Question',
          theme: AppTheme.lightTheme,
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        );
      },
      loading: () => MaterialApp(
        title: 'Daily Family Question',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (error, stack) => MaterialApp(
        title: 'Daily Family Question',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Text('초기화 실패: $error'),
          ),
        ),
      ),
    );
  }
}
