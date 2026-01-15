import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_themes.dart';
import 'core/localization/app_localizations.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/rates/presentation/providers/rates_provider.dart';
import 'features/calculator/presentation/providers/calculator_provider.dart';
import 'navigation/main_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Settings Provider
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..loadSettings(),
        ),
        
        // Rates Provider
        ChangeNotifierProvider(
          create: (_) => RatesProvider()..initialize(),
        ),
        
        // Calculator Provider (necesita RatesProvider)
        ChangeNotifierProxyProvider<RatesProvider, CalculatorProvider>(
          create: (context) => CalculatorProvider(
            ratesProvider: context.read<RatesProvider>(),
          ),
          update: (context, ratesProvider, previousCalculator) {
            if (previousCalculator == null) {
              return CalculatorProvider(ratesProvider: ratesProvider);
            }
            previousCalculator.refreshRates();
            return previousCalculator;
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Tasas de Cambio VE',
            debugShowCheckedModeBanner: false,
            
            // Tema
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            
            // NUEVO: Localización
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}