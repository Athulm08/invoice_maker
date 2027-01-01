import 'package:flutter/material.dart';
import '../models/invoice_document.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/profile_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/customers/customers_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/invoice/invoice_form_screen.dart';
import '../screens/preview/preview_screen.dart';
import '../screens/products/products_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/settings/company_profile_screen.dart';
import '../screens/settings/settings_screen.dart';
import 'home_shell.dart';

class AppRoutes {
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String customers = '/customers';
  static const String products = '/products';
  static const String invoiceForm = '/invoice-form';
  static const String preview = '/preview';
  static const String history = '/history';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String companyProfile = '/company-profile';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeShell());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case customers:
        return MaterialPageRoute(builder: (_) => const CustomersScreen());
      case products:
        return MaterialPageRoute(builder: (_) => const ProductsScreen());
      case invoiceForm:
        final type = routeSettings.arguments is DocumentType
            ? routeSettings.arguments as DocumentType
            : DocumentType.invoice;
        return MaterialPageRoute(
          builder: (_) => InvoiceFormScreen(initialType: type),
        );
      case preview:
        final id = routeSettings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => PreviewScreen(documentId: id),
        );
      case history:
        return MaterialPageRoute(builder: (_) => const HistoryScreen());
      case reports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());
      case settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case companyProfile:
        return MaterialPageRoute(builder: (_) => const CompanyProfileScreen());
      default:
        return MaterialPageRoute(builder: (_) => const HomeShell());
    }
  }
}
