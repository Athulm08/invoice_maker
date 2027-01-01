import '../models/app_settings.dart';
import '../models/invoice_document.dart';

class DocumentNumbering {
  /// Generates the next sequential document number based on prefix, starting number,
  /// and existing documents of the same type.
  static String nextNumber({
    required DocumentType type,
    required AppSettings settings,
    required List<InvoiceDocument> existing,
  }) {
    String prefix;
    int start;
    switch (type) {
      case DocumentType.invoice:
        prefix = settings.invoicePrefix;
        start = settings.invoiceStartingNumber;
        break;
      case DocumentType.estimate:
        prefix = settings.estimatePrefix;
        start = settings.estimateStartingNumber;
        break;
      case DocumentType.quotation:
        prefix = settings.quotationPrefix;
        start = settings.quotationStartingNumber;
        break;
    }

    int maxSeq = start - 1;
    final regex = RegExp(r'(\d+)$');
    for (final doc in existing) {
      if (doc.type != type) continue;
      if (prefix.isNotEmpty && !doc.documentNumber.startsWith(prefix)) continue;
      final match = regex.firstMatch(doc.documentNumber);
      if (match != null) {
        final parsed = int.tryParse(match.group(1)!);
        if (parsed != null && parsed > maxSeq) {
          maxSeq = parsed;
        }
      }
    }

    final next = maxSeq + 1;
    final padded = next.toString().padLeft(settings.numberPadding, '0');
    return '$prefix$padded';
  }

  static String preview(String prefix, int number, int padding) {
    return '$prefix${number.toString().padLeft(padding, '0')}';
  }
}
