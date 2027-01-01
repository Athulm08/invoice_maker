import 'dart:convert';
import 'invoice_document.dart';

enum LogoPosition {
  left,
  center,
  right;

  String get label {
    switch (this) {
      case LogoPosition.left:
        return 'Left';
      case LogoPosition.center:
        return 'Center';
      case LogoPosition.right:
        return 'Right';
    }
  }
}

class AppSettings {
  // Numbering
  final String invoicePrefix;
  final int invoiceStartingNumber;
  final String estimatePrefix;
  final int estimateStartingNumber;
  final String quotationPrefix;
  final int quotationStartingNumber;
  final int numberPadding;

  // Format
  final String currencySymbol;
  final String dateFormat;

  // Tax defaults
  final GstMode defaultGstMode;
  final double defaultGstRate;
  final bool defaultApplyRoundOff;

  // PDF layout options
  final LogoPosition logoPosition;
  final bool showSignature;
  final bool showSeal;
  final bool showBankDetails;
  final bool showSpecifications;
  final bool showDeclaration;
  final String footerText;
  final String pageSize; // 'A4' or 'Letter'

  // Security
  final bool requireAuthOnLaunch;

  const AppSettings({
    this.invoicePrefix = 'INV-',
    this.invoiceStartingNumber = 1,
    this.estimatePrefix = 'EST-',
    this.estimateStartingNumber = 1,
    this.quotationPrefix = 'QTN-',
    this.quotationStartingNumber = 1,
    this.numberPadding = 4,
    this.currencySymbol = '₹',
    this.dateFormat = 'dd/MM/yyyy',
    this.defaultGstMode = GstMode.cgstSgst,
    this.defaultGstRate = 18,
    this.defaultApplyRoundOff = true,
    this.logoPosition = LogoPosition.center,
    this.showSignature = true,
    this.showSeal = true,
    this.showBankDetails = true,
    this.showSpecifications = true,
    this.showDeclaration = true,
    this.footerText = 'Thank you for your business!',
    this.pageSize = 'A4',
    this.requireAuthOnLaunch = false,
  });

  AppSettings copyWith({
    String? invoicePrefix,
    int? invoiceStartingNumber,
    String? estimatePrefix,
    int? estimateStartingNumber,
    String? quotationPrefix,
    int? quotationStartingNumber,
    int? numberPadding,
    String? currencySymbol,
    String? dateFormat,
    GstMode? defaultGstMode,
    double? defaultGstRate,
    bool? defaultApplyRoundOff,
    LogoPosition? logoPosition,
    bool? showSignature,
    bool? showSeal,
    bool? showBankDetails,
    bool? showSpecifications,
    bool? showDeclaration,
    String? footerText,
    String? pageSize,
    bool? requireAuthOnLaunch,
  }) {
    return AppSettings(
      invoicePrefix: invoicePrefix ?? this.invoicePrefix,
      invoiceStartingNumber:
          invoiceStartingNumber ?? this.invoiceStartingNumber,
      estimatePrefix: estimatePrefix ?? this.estimatePrefix,
      estimateStartingNumber:
          estimateStartingNumber ?? this.estimateStartingNumber,
      quotationPrefix: quotationPrefix ?? this.quotationPrefix,
      quotationStartingNumber:
          quotationStartingNumber ?? this.quotationStartingNumber,
      numberPadding: numberPadding ?? this.numberPadding,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      dateFormat: dateFormat ?? this.dateFormat,
      defaultGstMode: defaultGstMode ?? this.defaultGstMode,
      defaultGstRate: defaultGstRate ?? this.defaultGstRate,
      defaultApplyRoundOff: defaultApplyRoundOff ?? this.defaultApplyRoundOff,
      logoPosition: logoPosition ?? this.logoPosition,
      showSignature: showSignature ?? this.showSignature,
      showSeal: showSeal ?? this.showSeal,
      showBankDetails: showBankDetails ?? this.showBankDetails,
      showSpecifications: showSpecifications ?? this.showSpecifications,
      showDeclaration: showDeclaration ?? this.showDeclaration,
      footerText: footerText ?? this.footerText,
      pageSize: pageSize ?? this.pageSize,
      requireAuthOnLaunch: requireAuthOnLaunch ?? this.requireAuthOnLaunch,
    );
  }

  Map<String, dynamic> toMap() => {
        'invoicePrefix': invoicePrefix,
        'invoiceStartingNumber': invoiceStartingNumber,
        'estimatePrefix': estimatePrefix,
        'estimateStartingNumber': estimateStartingNumber,
        'quotationPrefix': quotationPrefix,
        'quotationStartingNumber': quotationStartingNumber,
        'numberPadding': numberPadding,
        'currencySymbol': currencySymbol,
        'dateFormat': dateFormat,
        'defaultGstMode': defaultGstMode.name,
        'defaultGstRate': defaultGstRate,
        'defaultApplyRoundOff': defaultApplyRoundOff,
        'logoPosition': logoPosition.name,
        'showSignature': showSignature,
        'showSeal': showSeal,
        'showBankDetails': showBankDetails,
        'showSpecifications': showSpecifications,
        'showDeclaration': showDeclaration,
        'footerText': footerText,
        'pageSize': pageSize,
        'requireAuthOnLaunch': requireAuthOnLaunch,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    final gstName = map['defaultGstMode'] as String? ?? 'cgstSgst';
    final posName = map['logoPosition'] as String? ?? 'center';
    return AppSettings(
      invoicePrefix: map['invoicePrefix'] as String? ?? 'INV-',
      invoiceStartingNumber:
          (map['invoiceStartingNumber'] as num?)?.toInt() ?? 1,
      estimatePrefix: map['estimatePrefix'] as String? ?? 'EST-',
      estimateStartingNumber:
          (map['estimateStartingNumber'] as num?)?.toInt() ?? 1,
      quotationPrefix: map['quotationPrefix'] as String? ?? 'QTN-',
      quotationStartingNumber:
          (map['quotationStartingNumber'] as num?)?.toInt() ?? 1,
      numberPadding: (map['numberPadding'] as num?)?.toInt() ?? 4,
      currencySymbol: map['currencySymbol'] as String? ?? '₹',
      dateFormat: map['dateFormat'] as String? ?? 'dd/MM/yyyy',
      defaultGstMode: GstMode.values.firstWhere(
        (e) => e.name == gstName,
        orElse: () => GstMode.cgstSgst,
      ),
      defaultGstRate: (map['defaultGstRate'] as num?)?.toDouble() ?? 18,
      defaultApplyRoundOff: map['defaultApplyRoundOff'] as bool? ?? true,
      logoPosition: LogoPosition.values.firstWhere(
        (e) => e.name == posName,
        orElse: () => LogoPosition.center,
      ),
      showSignature: map['showSignature'] as bool? ?? true,
      showSeal: map['showSeal'] as bool? ?? true,
      showBankDetails: map['showBankDetails'] as bool? ?? true,
      showSpecifications: map['showSpecifications'] as bool? ?? true,
      showDeclaration: map['showDeclaration'] as bool? ?? true,
      footerText:
          map['footerText'] as String? ?? 'Thank you for your business!',
      pageSize: map['pageSize'] as String? ?? 'A4',
      requireAuthOnLaunch: map['requireAuthOnLaunch'] as bool? ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory AppSettings.fromJson(String source) =>
      AppSettings.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
