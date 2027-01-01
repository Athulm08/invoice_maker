import 'package:flutter/material.dart';

/// Indian States & Union Territories mapped to their 2-digit GST state codes.
class IndianStateInfo {
  final String name;
  final String code;

  const IndianStateInfo(this.name, this.code);

  @override
  String toString() => '$name ($code)';
}

class AppConstants {
  static const String appName = 'Invoice Maker';

  static const List<IndianStateInfo> indianStates = [
    IndianStateInfo('Jammu and Kashmir', '01'),
    IndianStateInfo('Himachal Pradesh', '02'),
    IndianStateInfo('Punjab', '03'),
    IndianStateInfo('Chandigarh', '04'),
    IndianStateInfo('Uttarakhand', '05'),
    IndianStateInfo('Haryana', '06'),
    IndianStateInfo('Delhi', '07'),
    IndianStateInfo('Rajasthan', '08'),
    IndianStateInfo('Uttar Pradesh', '09'),
    IndianStateInfo('Bihar', '10'),
    IndianStateInfo('Sikkim', '11'),
    IndianStateInfo('Arunachal Pradesh', '12'),
    IndianStateInfo('Nagaland', '13'),
    IndianStateInfo('Manipur', '14'),
    IndianStateInfo('Mizoram', '15'),
    IndianStateInfo('Tripura', '16'),
    IndianStateInfo('Meghalaya', '17'),
    IndianStateInfo('Assam', '18'),
    IndianStateInfo('West Bengal', '19'),
    IndianStateInfo('Jharkhand', '20'),
    IndianStateInfo('Odisha', '21'),
    IndianStateInfo('Chhattisgarh', '22'),
    IndianStateInfo('Madhya Pradesh', '23'),
    IndianStateInfo('Gujarat', '24'),
    IndianStateInfo('Dadra and Nagar Haveli and Daman and Diu', '26'),
    IndianStateInfo('Maharashtra', '27'),
    IndianStateInfo('Andhra Pradesh', '37'),
    IndianStateInfo('Karnataka', '29'),
    IndianStateInfo('Goa', '30'),
    IndianStateInfo('Lakshadweep', '31'),
    IndianStateInfo('Kerala', '32'),
    IndianStateInfo('Tamil Nadu', '33'),
    IndianStateInfo('Puducherry', '34'),
    IndianStateInfo('Andaman and Nicobar Islands', '35'),
    IndianStateInfo('Telangana', '36'),
    IndianStateInfo('Ladakh', '38'),
  ];

  static String? stateCodeForName(String name) {
    final normalized = name.trim().toLowerCase();
    for (final s in indianStates) {
      if (s.name.toLowerCase() == normalized) return s.code;
    }
    return null;
  }

  static String? stateNameForCode(String code) {
    final normalized = code.trim().padLeft(2, '0');
    for (final s in indianStates) {
      if (s.code == normalized) return s.name;
    }
    return null;
  }

  static const List<String> units = [
    'NOS',
    'PCS',
    'SQFT',
    'SQM',
    'RFT',
    'MTR',
    'KG',
    'QTL',
    'TON',
    'LTR',
    'BOX',
    'SET',
    'PAIR',
    'HRS',
    'DAY',
    'JOB',
    'LS',
  ];

  static const List<double> commonGstRates = [0, 5, 12, 18, 28];

  static const List<String> dateFormats = [
    'dd/MM/yyyy',
    'dd-MM-yyyy',
    'yyyy-MM-dd',
    'dd MMM yyyy',
  ];

  static const String defaultDeclaration =
      'We declare that this document shows the actual price of the goods/services described and that all particulars are true and correct. Goods once sold will not be taken back or exchanged. Subject to local jurisdiction only.';

  static const List<MapEntry<String, String>> defaultSpecTemplates = [
    MapEntry('Window Frame', 'TATA GALVANO / GI Section 1.2mm'),
    MapEntry('Glass Frame', 'TATA GI Pipe with 4mm plain glass'),
    MapEntry('Safety Grill', 'APOLLO Square Pipe 10x10mm'),
    MapEntry('Finish & Packing', '2 Pack Epoxy Primer & Enamel Paint'),
    MapEntry('Payment Terms', '50% Advance along with PO, balance before dispatch'),
    MapEntry('Delivery Period', '10 - 14 working days from receipt of advance'),
    MapEntry('Warranty', '1 year against manufacturing defects'),
  ];

  // Brand palette
  static const Color primaryColor = Color(0xFF1E3A8A); // Deep corporate indigo
  static const Color primaryLight = Color(0xFF3B82F6);
  static const Color accentColor = Color(0xFF0F766E); // Teal accent
  static const Color surfaceColor = Color(0xFFF8FAFC);
  static const Color cardColor = Colors.white;
  static const Color borderColor = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color successColor = Color(0xFF15803D);
  static const Color warningColor = Color(0xFFB45309);
  static const Color errorColor = Color(0xFFB91C1C);
}
