import 'dart:convert';
import 'invoice_item.dart';
import 'material_spec.dart';

enum DocumentType {
  invoice,
  estimate,
  quotation;

  String get label {
    switch (this) {
      case DocumentType.invoice:
        return 'Invoice';
      case DocumentType.estimate:
        return 'Estimate';
      case DocumentType.quotation:
        return 'Quotation';
    }
  }

  String get pdfHeading {
    switch (this) {
      case DocumentType.invoice:
        return 'TAX INVOICE';
      case DocumentType.estimate:
        return 'ESTIMATE';
      case DocumentType.quotation:
        return 'QUOTATION';
    }
  }

  String get numberLabel {
    switch (this) {
      case DocumentType.invoice:
        return 'Invoice No.';
      case DocumentType.estimate:
        return 'Estimate No.';
      case DocumentType.quotation:
        return 'Quotation No.';
    }
  }
}

enum DocumentStatus {
  draft,
  sent,
  pending,
  partiallyPaid,
  paid,
  cancelled;

  String get label {
    switch (this) {
      case DocumentStatus.draft:
        return 'Draft';
      case DocumentStatus.sent:
        return 'Sent';
      case DocumentStatus.pending:
        return 'Pending';
      case DocumentStatus.partiallyPaid:
        return 'Partial';
      case DocumentStatus.paid:
        return 'Paid';
      case DocumentStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum DiscountType {
  amount,
  percentage;

  String get label => this == DiscountType.percentage ? '%' : '₹';
}

enum GstMode {
  none,
  cgstSgst,
  igst;

  String get label {
    switch (this) {
      case GstMode.none:
        return 'No GST';
      case GstMode.cgstSgst:
        return 'CGST + SGST (Intra-State)';
      case GstMode.igst:
        return 'IGST (Inter-State)';
    }
  }
}

class InvoiceDocument {
  final String id;
  final DocumentType type;
  final DocumentStatus status;
  final String documentNumber;
  final DateTime documentDate;
  final String poNumber;
  final DateTime? poDate;
  final String destination;
  final String contactNumber;

  // Buyer snapshot (preserved even if customer record changes later)
  final String? customerId;
  final String buyerName;
  final String buyerAddress;
  final String buyerDistrict;
  final String buyerState;
  final String buyerPinCode;
  final String buyerPhone;
  final String buyerEmail;
  final String buyerGstin;
  final String buyerStateCode;

  // Line items & specs
  final List<InvoiceItem> items;
  final List<MaterialSpec> specifications;

  // Tax & Discount inputs
  final DiscountType discountType;
  final double discountValue;
  final GstMode gstMode;
  final double gstRate;
  final bool applyRoundOff;

  // Computed / cached financial summary
  final double subtotal;
  final double discountAmount;
  final double taxableAmount;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double roundOff;
  final double grandTotal;
  final double amountPaid;

  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InvoiceDocument({
    required this.id,
    required this.type,
    this.status = DocumentStatus.pending,
    required this.documentNumber,
    required this.documentDate,
    this.poNumber = '',
    this.poDate,
    this.destination = '',
    this.contactNumber = '',
    this.customerId,
    required this.buyerName,
    this.buyerAddress = '',
    this.buyerDistrict = '',
    this.buyerState = '',
    this.buyerPinCode = '',
    this.buyerPhone = '',
    this.buyerEmail = '',
    this.buyerGstin = '',
    this.buyerStateCode = '',
    this.items = const [],
    this.specifications = const [],
    this.discountType = DiscountType.amount,
    this.discountValue = 0,
    this.gstMode = GstMode.none,
    this.gstRate = 0,
    this.applyRoundOff = true,
    this.subtotal = 0,
    this.discountAmount = 0,
    this.taxableAmount = 0,
    this.cgstAmount = 0,
    this.sgstAmount = 0,
    this.igstAmount = 0,
    this.roundOff = 0,
    this.grandTotal = 0,
    this.amountPaid = 0,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  double get totalTax =>
      double.parse((cgstAmount + sgstAmount + igstAmount).toStringAsFixed(2));

  double get pendingAmount {
    if (status == DocumentStatus.paid || status == DocumentStatus.cancelled) {
      return 0;
    }
    final remaining = grandTotal - amountPaid;
    return remaining > 0 ? double.parse(remaining.toStringAsFixed(2)) : 0;
  }

  String get buyerFullAddress {
    final parts = [
      buyerAddress.trim(),
      buyerDistrict.trim(),
      if (buyerState.trim().isNotEmpty && buyerPinCode.trim().isNotEmpty)
        '${buyerState.trim()} - ${buyerPinCode.trim()}'
      else ...[
        buyerState.trim(),
        buyerPinCode.trim(),
      ],
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }

  String get buyerStateWithCode {
    if (buyerState.trim().isEmpty && buyerStateCode.trim().isEmpty) return '';
    if (buyerStateCode.trim().isEmpty) return buyerState.trim();
    if (buyerState.trim().isEmpty) return 'Code: ${buyerStateCode.trim()}';
    return '${buyerState.trim()} (Code: ${buyerStateCode.trim()})';
  }

  InvoiceDocument copyWith({
    String? id,
    DocumentType? type,
    DocumentStatus? status,
    String? documentNumber,
    DateTime? documentDate,
    String? poNumber,
    DateTime? poDate,
    bool clearPoDate = false,
    String? destination,
    String? contactNumber,
    String? customerId,
    String? buyerName,
    String? buyerAddress,
    String? buyerDistrict,
    String? buyerState,
    String? buyerPinCode,
    String? buyerPhone,
    String? buyerEmail,
    String? buyerGstin,
    String? buyerStateCode,
    List<InvoiceItem>? items,
    List<MaterialSpec>? specifications,
    DiscountType? discountType,
    double? discountValue,
    GstMode? gstMode,
    double? gstRate,
    bool? applyRoundOff,
    double? subtotal,
    double? discountAmount,
    double? taxableAmount,
    double? cgstAmount,
    double? sgstAmount,
    double? igstAmount,
    double? roundOff,
    double? grandTotal,
    double? amountPaid,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InvoiceDocument(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      documentNumber: documentNumber ?? this.documentNumber,
      documentDate: documentDate ?? this.documentDate,
      poNumber: poNumber ?? this.poNumber,
      poDate: clearPoDate ? null : (poDate ?? this.poDate),
      destination: destination ?? this.destination,
      contactNumber: contactNumber ?? this.contactNumber,
      customerId: customerId ?? this.customerId,
      buyerName: buyerName ?? this.buyerName,
      buyerAddress: buyerAddress ?? this.buyerAddress,
      buyerDistrict: buyerDistrict ?? this.buyerDistrict,
      buyerState: buyerState ?? this.buyerState,
      buyerPinCode: buyerPinCode ?? this.buyerPinCode,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      buyerEmail: buyerEmail ?? this.buyerEmail,
      buyerGstin: buyerGstin ?? this.buyerGstin,
      buyerStateCode: buyerStateCode ?? this.buyerStateCode,
      items: items ?? this.items,
      specifications: specifications ?? this.specifications,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      gstMode: gstMode ?? this.gstMode,
      gstRate: gstRate ?? this.gstRate,
      applyRoundOff: applyRoundOff ?? this.applyRoundOff,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      taxableAmount: taxableAmount ?? this.taxableAmount,
      cgstAmount: cgstAmount ?? this.cgstAmount,
      sgstAmount: sgstAmount ?? this.sgstAmount,
      igstAmount: igstAmount ?? this.igstAmount,
      roundOff: roundOff ?? this.roundOff,
      grandTotal: grandTotal ?? this.grandTotal,
      amountPaid: amountPaid ?? this.amountPaid,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'status': status.name,
        'documentNumber': documentNumber,
        'documentDate': documentDate.toIso8601String(),
        'poNumber': poNumber,
        'poDate': poDate?.toIso8601String(),
        'destination': destination,
        'contactNumber': contactNumber,
        'customerId': customerId,
        'buyerName': buyerName,
        'buyerAddress': buyerAddress,
        'buyerDistrict': buyerDistrict,
        'buyerState': buyerState,
        'buyerPinCode': buyerPinCode,
        'buyerPhone': buyerPhone,
        'buyerEmail': buyerEmail,
        'buyerGstin': buyerGstin,
        'buyerStateCode': buyerStateCode,
        'items': items.map((e) => e.toMap()).toList(),
        'specifications': specifications.map((e) => e.toMap()).toList(),
        'discountType': discountType.name,
        'discountValue': discountValue,
        'gstMode': gstMode.name,
        'gstRate': gstRate,
        'applyRoundOff': applyRoundOff,
        'subtotal': subtotal,
        'discountAmount': discountAmount,
        'taxableAmount': taxableAmount,
        'cgstAmount': cgstAmount,
        'sgstAmount': sgstAmount,
        'igstAmount': igstAmount,
        'roundOff': roundOff,
        'grandTotal': grandTotal,
        'amountPaid': amountPaid,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory InvoiceDocument.fromMap(Map<String, dynamic> map) {
    final typeName = map['type'] as String? ?? 'invoice';
    final statusName = map['status'] as String? ?? 'pending';
    final discountName = map['discountType'] as String? ?? 'amount';
    final gstModeName = map['gstMode'] as String? ?? 'none';

    return InvoiceDocument(
      id: map['id'] as String? ?? '',
      type: DocumentType.values.firstWhere(
        (e) => e.name == typeName,
        orElse: () => DocumentType.invoice,
      ),
      status: DocumentStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => DocumentStatus.pending,
      ),
      documentNumber: map['documentNumber'] as String? ?? '',
      documentDate: DateTime.tryParse(map['documentDate'] as String? ?? '') ??
          DateTime.now(),
      poNumber: map['poNumber'] as String? ?? '',
      poDate: map['poDate'] != null
          ? DateTime.tryParse(map['poDate'] as String)
          : null,
      destination: map['destination'] as String? ?? '',
      contactNumber: map['contactNumber'] as String? ?? '',
      customerId: map['customerId'] as String?,
      buyerName: map['buyerName'] as String? ?? '',
      buyerAddress: map['buyerAddress'] as String? ?? '',
      buyerDistrict: map['buyerDistrict'] as String? ?? '',
      buyerState: map['buyerState'] as String? ?? '',
      buyerPinCode: map['buyerPinCode'] as String? ?? '',
      buyerPhone: map['buyerPhone'] as String? ?? '',
      buyerEmail: map['buyerEmail'] as String? ?? '',
      buyerGstin: map['buyerGstin'] as String? ?? '',
      buyerStateCode: map['buyerStateCode'] as String? ?? '',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((e) => InvoiceItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      specifications: (map['specifications'] as List<dynamic>? ?? [])
          .map((e) => MaterialSpec.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      discountType: DiscountType.values.firstWhere(
        (e) => e.name == discountName,
        orElse: () => DiscountType.amount,
      ),
      discountValue: (map['discountValue'] as num?)?.toDouble() ?? 0,
      gstMode: GstMode.values.firstWhere(
        (e) => e.name == gstModeName,
        orElse: () => GstMode.none,
      ),
      gstRate: (map['gstRate'] as num?)?.toDouble() ?? 0,
      applyRoundOff: map['applyRoundOff'] as bool? ?? true,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0,
      taxableAmount: (map['taxableAmount'] as num?)?.toDouble() ?? 0,
      cgstAmount: (map['cgstAmount'] as num?)?.toDouble() ?? 0,
      sgstAmount: (map['sgstAmount'] as num?)?.toDouble() ?? 0,
      igstAmount: (map['igstAmount'] as num?)?.toDouble() ?? 0,
      roundOff: (map['roundOff'] as num?)?.toDouble() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toDouble() ?? 0,
      amountPaid: (map['amountPaid'] as num?)?.toDouble() ?? 0,
      notes: map['notes'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory InvoiceDocument.fromJson(String source) =>
      InvoiceDocument.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
