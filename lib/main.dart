import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

import 'config/api_config.dart';
import 'screens/menu_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.init();
  runApp(const RestaurantApp());
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = AppTheme.light;
    final textTheme = GoogleFonts.notoSansArabicTextTheme(baseTheme.textTheme);

    return MaterialApp(
      title: 'ڕێستۆرانتەکەم',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        textTheme: textTheme,
        inputDecorationTheme: baseTheme.inputDecorationTheme.copyWith(
          hintStyle: GoogleFonts.notoSansArabic(
            color: AppColors.textMuted,
            fontSize: 14,
          ),
        ),
      ),
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        // Kurdish (ku) uses Arabic script — use Arabic Material localizations
        if (locale == null) return const Locale('ar');
        if (locale.languageCode == 'ku' || locale.languageCode == 'ar') {
          return const Locale('ar');
        }
        return const Locale('en');
      },
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const MenuScreen(),
    );
  }
}
