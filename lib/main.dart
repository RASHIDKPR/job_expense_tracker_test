import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_lock_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: FutureBuilder<bool>(
        future: AppLockService.isLockEnabled(),
        builder: (context, lockSnapshot) {
          if (!lockSnapshot.hasData) {
            return const MaterialApp(
              home: Scaffold(body: Center(child: CircularProgressIndicator())),
            );
          }

          return FutureBuilder<bool>(
            future: AppLockService.hasPin(),
            builder: (context, pinSnapshot) {
              if (!pinSnapshot.hasData) {
                return const MaterialApp(
                  home: Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              final shouldLock = lockSnapshot.data! && pinSnapshot.data!;

              return FutureBuilder<bool>(
                future: SharedPreferences.getInstance().then(
                  (p) => p.getBool('onboarding_done') ?? false,
                ),
                builder: (context, onboardingSnapshot) {
                  if (!onboardingSnapshot.hasData) {
                    return const MaterialApp(
                      home: Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }

                  return Consumer<ThemeProvider>(
                    builder: (context, theme, _) {
                      return MaterialApp(
                        debugShowCheckedModeBanner: false,
                        theme: theme.currentTheme,
                        home: onboardingSnapshot.data!
                            ? (shouldLock
                                  ? const LockScreen()
                                  : const HomeScreen())
                            : const OnboardingScreen(),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
