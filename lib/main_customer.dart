// ignore: unnecessary_import
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'core/config/app_config.dart';
import 'core/config/app_theme.dart';
import 'core/storage/session_storage.dart';
import 'core/network/api_client.dart';
import 'core/services/app_update_service.dart';
import 'core/utils/app_locale.dart';
import 'core/widgets/velora_loading.dart';
import 'features/fnb_customer/screens/customer_login_screen.dart';
import 'core/utils/fallback_localizations.dart';
import 'features/fnb_customer/screens/customer_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.initialize(
    AppConfig(
      flavor: AppFlavor.customer,
      appName: 'Velora Self-Order',
    ),
  );
  debugPrint('🚀 [ENTRY] main_customer.dart flavor=${AppConfig.instance.flavor.name} app=${AppConfig.instance.appName}');

  try {
    await initAppLocale();
    await SessionStorage.init();
    ApiClient.init();
    AppUpdateService.init();
  } catch (e) {
    debugPrint('Bootstrap customer app error: $e');
  }

  runApp(const CustomerSelfOrderApp());
}

class CustomerSelfOrderApp extends StatefulWidget {
  const CustomerSelfOrderApp({super.key});

  @override
  State<CustomerSelfOrderApp> createState() => _CustomerSelfOrderAppState();
}

class _CustomerSelfOrderAppState extends State<CustomerSelfOrderApp> {
  static final ThemeData _lightTheme = AppTheme.build(AppFlavor.customer, Brightness.light);
  static final ThemeData _darkTheme = AppTheme.build(AppFlavor.customer, Brightness.dark);

  bool _isChecking = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkInitialAuth();
  }

  Future<void> _checkInitialAuth() async {
    final token = await SessionStorage.instance.getAuthToken();
    if (mounted) {
      setState(() {
        _isLoggedIn = token != null && token.isNotEmpty;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppUpdateService.navigatorKey,
      title: 'Velora Self-Order',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [
        Locale('id', 'ID'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.ltr,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: _lightTheme,
      darkTheme: _darkTheme,
      themeMode: ThemeMode.system,
      home: _isChecking
          ? Scaffold(
              body: VeloraOrbitLoader.page(
                label: 'Menyiapkan Velora Self-Order...',
              ),
            )
          : (_isLoggedIn
              ? CustomerHomeScreen(
                  onLogout: () async {
                    await SessionStorage.instance.clearAuthToken();
                    if (mounted) setState(() => _isLoggedIn = false);
                  },
                )
              : CustomerLoginScreen(
                  onLoginSuccess: () => setState(() => _isLoggedIn = true),
                )),
    );
  }
}
