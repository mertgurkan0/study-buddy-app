import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import '../shared/theme/stu_theme.dart';

/// Root application widget for StuBuddy.
///
/// This widget sets up the MaterialApp.router with theming and go_router.
/// The ProviderScope is wrapped in main.dart.
class StuBuddyApp extends ConsumerWidget {
  const StuBuddyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'StudyBuddy',
      debugShowCheckedModeBanner: false,
      theme: StuTheme.light,
      routerConfig: router,
    );
  }
}
