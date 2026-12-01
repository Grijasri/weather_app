import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'weather_provider.dart';
import 'package:weather_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:weather_app/features/calendar/presentation/calendar_screen.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<WeatherProvider>().fetchWeather();
      }
    });
  }

  // Show logout confirmation dialog
  Future<void> confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text(
            'Are you sure you want to log out?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && mounted) {
      await logout();
    }
  }

  // Perform logout
  Future<void> logout() async {
    await context.read<AuthProvider>().signOut();

    if (!mounted) return;

    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    final weather = weatherProvider.weather;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather App'),
        centerTitle: true,
        actions: [
          // Google Calendar navigation
          IconButton(
            tooltip: 'Google Calendar',
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CalendarScreen(),
                ),
              );
            },
          ),

          // Profile navigation
          IconButton(
            tooltip: 'My Profile',
            icon: const Icon(Icons.person),
            onPressed: () {
              context.push('/profile');
            },
          ),

          // Logout with confirmation
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: confirmLogout,
          ),
        ],
      ),

      body: Center(
        child: weatherProvider.isLoading
            ? const CircularProgressIndicator()
            : weatherProvider.error != null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(weatherProvider.error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: weatherProvider.fetchWeather,
              child: const Text('Retry'),
            ),
          ],
        )
            : weather == null
            ? const Text('No weather data available')
            : Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.cloud,
                size: 100,
                color: Colors.blue,
              ),

              const SizedBox(height: 20),

              Text(
                weather.city,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                '${weather.temperature.toStringAsFixed(1)} °C',
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                weather.description,
                style: const TextStyle(fontSize: 20),
              ),

              const SizedBox(height: 20),

              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.water_drop,
                    color: Colors.blue,
                  ),
                  title: const Text('Humidity'),
                  trailing: Text(
                    '${weather.humidity}%',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: weatherProvider.fetchWeather,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Weather'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
