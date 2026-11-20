import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'weather_provider.dart';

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
        context.read<WeatherProvider>().fetchWeather();
     });
   }
   void logout() {
     Navigator.pushNamedAndRemoveUntil(
    context,
    '/',
        (route) => false,
  );
}
  @override
  Widget build(BuildContext context) {
  final provider = context.watch<WeatherProvider>();

  return Scaffold(
     appBar: AppBar(
     title: const Text('Weather App'),
     backgroundColor: Colors.blue,
     foregroundColor: Colors.white,
    actions: [
      IconButton(
       onPressed: provider.isLoading
     ? null
      : provider.fetchWeather,
      icon: const Icon(Icons.refresh),
      tooltip: 'Refresh Weather',
  ),
     IconButton(
         onPressed: logout,
         icon: const Icon(Icons.logout),
             tooltip: 'Logout',
         ),
     ],
  ),

      body: Center(
           child: provider.isLoading
          ? const Column(
              mainAxisAlignment: MainAxisAlignment.center,
         children: [
            CircularProgressIndicator(),
            SizedBox(height: 15),
            Text('Detecting your location...'),
            ],
      )

    : provider.error != null
        ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
        const Icon(
          Icons.location_off,
          size: 60,
          color: Colors.red,
        ),
        const SizedBox(height: 15),
        Text(
           provider.error!,
           textAlign: TextAlign.center,
        ),
        const SizedBox(height: 15),
        ElevatedButton(
           onPressed: provider.fetchWeather,
           child: const Text('Try Again'),
        ),],
           )

    : provider.weather == null
   ? const Text('No weather data available')

    : Column(
          mainAxisAlignment: MainAxisAlignment.center,
           children: [
             const Icon(
             Icons.location_on,
             color: Colors.red,
              size: 35,
          ),
           Text(
              provider.weather!.city,
              textAlign: TextAlign.center,
              style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
          ),
          ),

          const SizedBox(height: 20),

          const Icon(
            Icons.wb_sunny,
            size: 100,
            color: Colors.orange,
          ),

            const SizedBox(height: 10),

            Text(
               '${provider.weather!.temperature.toStringAsFixed(1)}°C',
                style: const TextStyle(
                fontSize: 45,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
               provider.weather!.description,
               style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 25),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                const Icon(
                Icons.water_drop,
                color: Colors.blue,
            ),
            const SizedBox(width: 10),
            Text(
              'Humidity: ${provider.weather!.humidity}%',
               style: const TextStyle(fontSize: 18),
            ),],
            ),
            ),),
       ],
       ),
  ),
);
}
}

