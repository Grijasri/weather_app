import 'package:go_router/go_router.dart';
import 'package:weather_app/features/auth/presentation/screen/login_screen.dart';
import 'package:weather_app/features/auth/presentation/screen/signup_screen.dart';
import 'package:weather_app/features/weather/presentation/weather_screen.dart';
import 'package:weather_app/features/profile/presentation/profile_screen.dart';
import 'package:weather_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:weather_app/features/calendar/presentation/calendar_screen.dart';
import 'package:weather_app/features/calendar/presentation/add_event_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/weather',
      builder: (context, state) => const WeatherScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/edit-profile',
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: '/calendar',
      builder: (context, state) => const CalendarScreen(),
    ),
    GoRoute(
      path: '/add-event',
      builder: (context, state) => const AddEventScreen(),
    ),
  ],
);
