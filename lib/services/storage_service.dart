import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Local persistence layer backed by SharedPreferences JSON storage.
/// Designed behind clean async methods so a remote backend (e.g. Firestore)
/// can be swapped in later without touching UI screens.
class StorageService {
  static const String _companyKey = 'im_company_profile_v1';
  static const String _customersKey = 'im_customers_v1';
  static const String _productsKey = 'im_products_v1';
  static const String _invoicesKey = 'im_invoices_v1';
  static const String _settingsKey = 'im_settings_v1';
  static const String _usersKey = 'im_users_v1';
  static const String _activeUserIdKey = 'im_active_user_id_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<CompanyProfile> loadCompanyProfile() async {
    final prefs = await _instance;
    final raw = prefs.getString(_companyKey);
    if (raw == null || raw.isEmpty) return const CompanyProfile();
    try {
      return CompanyProfile.fromJson(raw);
    } catch (_) {
      return const CompanyProfile();
    }
  }

  Future<void> saveCompanyProfile(CompanyProfile profile) async {
    final prefs = await _instance;
    await prefs.setString(_companyKey, profile.toJson());
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _instance;
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      return AppSettings.fromJson(raw);
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance;
    await prefs.setString(_settingsKey, settings.toJson());
  }

  Future<List<Customer>> loadCustomers() async {
    final prefs = await _instance;
    final raw = prefs.getString(_customersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Customer.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCustomers(List<Customer> customers) async {
    final prefs = await _instance;
    final encoded = jsonEncode(customers.map((e) => e.toMap()).toList());
    await prefs.setString(_customersKey, encoded);
  }

  Future<List<Product>> loadProducts() async {
    final prefs = await _instance;
    final raw = prefs.getString(_productsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Product.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveProducts(List<Product> products) async {
    final prefs = await _instance;
    final encoded = jsonEncode(products.map((e) => e.toMap()).toList());
    await prefs.setString(_productsKey, encoded);
  }

  Future<List<InvoiceDocument>> loadInvoices() async {
    final prefs = await _instance;
    final raw = prefs.getString(_invoicesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) =>
              InvoiceDocument.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveInvoices(List<InvoiceDocument> invoices) async {
    final prefs = await _instance;
    final encoded = jsonEncode(invoices.map((e) => e.toMap()).toList());
    await prefs.setString(_invoicesKey, encoded);
  }

  Future<List<UserAccount>> loadUsers() async {
    final prefs = await _instance;
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => UserAccount.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveUsers(List<UserAccount> users) async {
    final prefs = await _instance;
    final encoded = jsonEncode(users.map((e) => e.toMap()).toList());
    await prefs.setString(_usersKey, encoded);
  }

  Future<String?> loadActiveUserId() async {
    final prefs = await _instance;
    return prefs.getString(_activeUserIdKey);
  }

  Future<void> saveActiveUserId(String? userId) async {
    final prefs = await _instance;
    if (userId == null) {
      await prefs.remove(_activeUserIdKey);
    } else {
      await prefs.setString(_activeUserIdKey, userId);
    }
  }

  Future<void> clearBusinessData() async {
    final prefs = await _instance;
    await prefs.remove(_customersKey);
    await prefs.remove(_productsKey);
    await prefs.remove(_invoicesKey);
    await prefs.remove(_companyKey);
  }
}
