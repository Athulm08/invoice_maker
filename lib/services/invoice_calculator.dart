import '../models/invoice_document.dart';
import '../models/invoice_item.dart';

class CalculationSummary {
  final double subtotal;
  final double discountAmount;
  final double taxableAmount;
  final double cgstRate;
  final double sgstRate;
  final double igstRate;
  final double cgstAmount;
  final double sgstAmount;
  final double igstAmount;
  final double totalTax;
  final double beforeRoundOff;
  final double roundOff;
  final double grandTotal;

  const CalculationSummary({
    required this.subtotal,
    required this.discountAmount,
    required this.taxableAmount,
    required this.cgstRate,
    required this.sgstRate,
    required this.igstRate,
    required this.cgstAmount,
    required this.sgstAmount,
    required this.igstAmount,
    required this.totalTax,
    required this.beforeRoundOff,
    required this.roundOff,
    required this.grandTotal,
  });
}

class InvoiceCalculator {
  static double _round2(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  /// Auto-selects CGST+SGST for intra-state supply or IGST for inter-state supply.
  static GstMode suggestGstMode({
    required String companyStateCode,
    required String buyerStateCode,
    required GstMode fallback,
  }) {
    final c = companyStateCode.trim();
    final b = buyerStateCode.trim();
    if (c.isEmpty || b.isEmpty) return fallback;
    return c.padLeft(2, '0') == b.padLeft(2, '0')
        ? GstMode.cgstSgst
        : GstMode.igst;
  }

  static CalculationSummary calculate({
    required List<InvoiceItem> items,
    required DiscountType discountType,
    required double discountValue,
    required GstMode gstMode,
    required double gstRate,
    required bool applyRoundOff,
  }) {
    final subtotal = _round2(
      items.fold<double>(0, (sum, item) => sum + item.amount),
    );

    double rawDiscount;
    if (discountType == DiscountType.percentage) {
      final clampedPct = discountValue.clamp(0, 100);
      rawDiscount = subtotal * (clampedPct / 100);
    } else {
      rawDiscount = discountValue.clamp(0, subtotal);
    }
    final discountAmount = _round2(rawDiscount);
    final taxableAmount = _round2((subtotal - discountAmount).clamp(0, double.infinity));

    double cgstRate = 0;
    double sgstRate = 0;
    double igstRate = 0;
    double cgstAmount = 0;
    double sgstAmount = 0;
    double igstAmount = 0;

    final safeGstRate = gstRate.clamp(0, 100).toDouble();
    if (safeGstRate > 0) {
      switch (gstMode) {
        case GstMode.none:
          break;
        case GstMode.cgstSgst:
          cgstRate = safeGstRate / 2;
          sgstRate = safeGstRate / 2;
          cgstAmount = _round2(taxableAmount * cgstRate / 100);
          sgstAmount = _round2(taxableAmount * sgstRate / 100);
          break;
        case GstMode.igst:
          igstRate = safeGstRate;
          igstAmount = _round2(taxableAmount * igstRate / 100);
          break;
      }
    }

    final totalTax = _round2(cgstAmount + sgstAmount + igstAmount);
    final beforeRoundOff = _round2(taxableAmount + totalTax);

    double roundOff = 0;
    double grandTotal = beforeRoundOff;
    if (applyRoundOff) {
      grandTotal = beforeRoundOff.roundToDouble();
      roundOff = _round2(grandTotal - beforeRoundOff);
    }

    return CalculationSummary(
      subtotal: subtotal,
      discountAmount: discountAmount,
      taxableAmount: taxableAmount,
      cgstRate: cgstRate,
      sgstRate: sgstRate,
      igstRate: igstRate,
      cgstAmount: cgstAmount,
      sgstAmount: sgstAmount,
      igstAmount: igstAmount,
      totalTax: totalTax,
      beforeRoundOff: beforeRoundOff,
      roundOff: roundOff,
      grandTotal: grandTotal,
    );
  }

  static InvoiceDocument applyToDocument(InvoiceDocument doc) {
    final summary = calculate(
      items: doc.items,
      discountType: doc.discountType,
      discountValue: doc.discountValue,
      gstMode: doc.gstMode,
      gstRate: doc.gstRate,
      applyRoundOff: doc.applyRoundOff,
    );
    return doc.copyWith(
      subtotal: summary.subtotal,
      discountAmount: summary.discountAmount,
      taxableAmount: summary.taxableAmount,
      cgstAmount: summary.cgstAmount,
      sgstAmount: summary.sgstAmount,
      igstAmount: summary.igstAmount,
      roundOff: summary.roundOff,
      grandTotal: summary.grandTotal,
    );
  }
}
