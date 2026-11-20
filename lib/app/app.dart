
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:weather_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:weather_app/features/auth/presentation/screen/login_screen.dart';
import 'package:weather_app/features/auth/presentation/screen/signup_screen.dart';
import 'package:weather_app/features/weather/presentation/weather_provider.dart';
import 'package:weather_app/features/weather/presentation/weather_screen.dart';

import 'routes/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..initialize(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Weather App',
        initialRoute: AppRoutes.login,
        routes: {
          AppRoutes.login: (context) => const LoginScreen(),
          AppRoutes.signup: (context) => const SignupScreen(),
          AppRoutes.weather: (context) => const WeatherScreen(),
        },
      ),
    );
  }
}

