import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:app_sentinel/providers/alert_provider.dart';
import 'package:app_sentinel/providers/auth_provider.dart';
import 'package:app_sentinel/providers/dashboard_provider.dart';
import 'package:app_sentinel/providers/device_provider.dart';
import 'package:app_sentinel/providers/sensor_provider.dart';
import 'package:app_sentinel/providers/zone_provider.dart';
import 'package:app_sentinel/screens/splash_screen.dart';
import 'package:app_sentinel/services/api_service.dart';
import 'package:app_sentinel/services/storage_service.dart';
import 'package:app_sentinel/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SentinelApp());
}

class SentinelApp extends StatelessWidget {
  const SentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>(create: (_) => StorageService()),
        ProxyProvider<StorageService, ApiService>(
          update: (_, storageService, apiService) =>
              apiService ?? ApiService(storageService),
        ),
        ChangeNotifierProxyProvider2<StorageService, ApiService, AuthProvider>(
          create: (context) => AuthProvider(
            storageService: context.read<StorageService>(),
            apiService: context.read<ApiService>(),
          ),
          update: (_, storageService, apiService, previous) =>
              previous ??
              AuthProvider(
                storageService: storageService,
                apiService: apiService,
              ),
        ),
        ChangeNotifierProxyProvider<ApiService, DashboardProvider>(
          create: (context) => DashboardProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (_, apiService, previous) =>
              previous ?? DashboardProvider(apiService: apiService),
        ),
        ChangeNotifierProxyProvider<ApiService, AlertProvider>(
          create: (context) => AlertProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (_, apiService, previous) =>
              previous ?? AlertProvider(apiService: apiService),
        ),
        ChangeNotifierProxyProvider<ApiService, SensorProvider>(
          create: (context) => SensorProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (_, apiService, previous) =>
              previous ?? SensorProvider(apiService: apiService),
        ),
        ChangeNotifierProxyProvider<ApiService, DeviceProvider>(
          create: (context) => DeviceProvider(
            apiService: context.read<ApiService>(),
          ),
          update: (_, apiService, previous) =>
              previous ?? DeviceProvider(apiService: apiService),
        ),
        ChangeNotifierProvider<ZoneProvider>(
          create: (_) => ZoneProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Sentinel',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
