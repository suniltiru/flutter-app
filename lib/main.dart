import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/version_provider.dart';
import 'core/providers/navigation_provider.dart';
import 'core/providers/language_provider.dart';
import 'core/providers/mua_provider.dart';
import 'core/providers/booking_provider.dart';
import 'core/providers/chat_provider.dart';
import 'core/providers/notification_provider.dart';
import 'core/services/user_data_service.dart';
import 'features/auth/screens/splash_screen.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserDataService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => VersionProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => MuaProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title: 'MUA Match',
            theme: ThemeData(
              primarySwatch: Colors.red,
              brightness: Brightness.light,
              scaffoldBackgroundColor: Colors.white,
              fontFamily: 'ProximaNova',
              textTheme: const TextTheme(
                displayLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                displayMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                displaySmall: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineSmall: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                titleLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700),
                titleMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                titleSmall: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w600),
                bodyLarge: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
                bodyMedium: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
                bodySmall: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
              ),
            ),
            darkTheme: ThemeData(
              primarySwatch: Colors.red,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF121212),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF1E1E1E),
                foregroundColor: Colors.white,
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF1E1E1E),
                selectedItemColor: Color(0xFFF15E66),
                unselectedItemColor: Colors.grey,
              ),
              cardTheme: const CardTheme(
                color: Color(0xFF1E1E1E),
              ),
              fontFamily: 'ProximaNova',
              textTheme: const TextTheme(
                displayLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                displayMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                displaySmall: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                headlineSmall: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w800),
                titleLarge: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w700),
                titleMedium: TextStyle(
                    fontFamily: 'Poppins', fontWeight: FontWeight.w600),
                titleSmall: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w600),
                bodyLarge: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
                bodyMedium: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
                bodySmall: TextStyle(
                    fontFamily: 'ProximaNova', fontWeight: FontWeight.w400),
              ),
            ),
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''), // English
              Locale('nl', ''), // Dutch
              Locale('de', ''), // German
              Locale('fr', ''), // French
              Locale('es', ''), // Spanish
            ],
            locale: languageProvider.locale,
            localeResolutionCallback: (locale, supportedLocales) {
              // Check if the current locale is supported
              if (locale != null) {
                for (var supportedLocale in supportedLocales) {
                  if (supportedLocale.languageCode == locale.languageCode) {
                    return supportedLocale;
                  }
                }
              }
              // Fallback to English if locale is not supported
              return const Locale('en', '');
            },
          );
        },
      ),
    );
  }
}
