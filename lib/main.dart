import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'ui/home_page.dart';
import 'package:skyly/ui/app_splash_page.dart';

final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SkylyApp());
}

class SkylyApp extends StatelessWidget {
  const SkylyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Skyly',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home: AppSplashPage(next: const HomePage()),
        );
      },
    );
  }
}
