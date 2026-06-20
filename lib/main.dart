import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/storage/hive_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await HiveService.init();
  await HiveService.openBoxes();

  runApp(
    const ProviderScope(
      child: EwireShoppyApp(),
    ),
  );
}

class EwireShoppyApp extends ConsumerStatefulWidget {
  const EwireShoppyApp({super.key});

  @override
  ConsumerState<EwireShoppyApp> createState() => _EwireShoppyAppState();
}

class _EwireShoppyAppState extends ConsumerState<EwireShoppyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applySystemUi(ref.read(themeProvider));
    });
  }

  void _applySystemUi(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ThemeMode>(themeProvider, (_, next) {
      _applySystemUi(next);
    });

    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'Ewire Shoppy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      themeAnimationDuration: const Duration(milliseconds: 500),
      themeAnimationCurve: Curves.easeInOutCubic,
      routerConfig: appRouter,
    );
  }
}
