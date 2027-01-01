import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'apps/constants.dart';
import 'apps/home_shell.dart';
import 'apps/routes.dart';
import 'apps/theme.dart';
import 'providers/app_data_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final dataProvider = AppDataProvider(storage);
  final authProvider = AuthProvider(storage);

  await Future.wait([
    dataProvider.initialize(),
    authProvider.initialize(),
  ]);

  runApp(
    InvoiceMakerApp(
      dataProvider: dataProvider,
      authProvider: authProvider,
    ),
  );
}

class InvoiceMakerApp extends StatelessWidget {
  final AppDataProvider dataProvider;
  final AuthProvider authProvider;

  const InvoiceMakerApp({
    super.key,
    required this.dataProvider,
    required this.authProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: dataProvider),
        ChangeNotifierProvider.value(value: authProvider),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const _AppGate(),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final auth = context.watch<AuthProvider>();

    if (!data.isLoaded || !auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (data.settings.requireAuthOnLaunch &&
        auth.hasAnyAccount &&
        !auth.isLoggedIn) {
      return const LoginScreen(canSkip: false);
    }

    return const HomeShell();
  }
}
