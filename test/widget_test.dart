import 'package:flutter_test/flutter_test.dart';
import 'package:invoice_maker/models/models.dart';
import 'package:invoice_maker/services/amount_in_words.dart';
import 'package:invoice_maker/services/document_numbering.dart';
import 'package:invoice_maker/services/invoice_calculator.dart';

void main() {
  group('AmountInWords', () {
    test('converts whole Indian rupees accurately', () {
      expect(
        AmountInWords.convert(67600),
        'Sixty Seven Thousand Six Hundred Rupees Only',
      );
      expect(
        AmountInWords.convert(1250000),
        'Twelve Lakh Fifty Thousand Rupees Only',
      );
      expect(
        AmountInWords.convert(10000000),
        'One Crore Rupees Only',
      );
    });

    test('converts rupees and paise', () {
      expect(
        AmountInWords.convert(4100.45),
        'Four Thousand One Hundred Rupees and Forty Five Paise Only',
      );
    });
  });

  group('InvoiceCalculator', () {
    final items = [
      const InvoiceItem(
        id: '1',
        name: 'Steel Window 100x135',
        quantity: 4,
        unit: 'NOS',
        rate: 6850.10,
      ),
      const InvoiceItem(
        id: '2',
        name: 'Steel Window 150x135',
        quantity: 1,
        unit: 'NOS',
        rate: 9400,
      ),
      const InvoiceItem(
        id: '3',
        name: 'Ventilator',
        quantity: 2,
        unit: 'NOS',
        rate: 2100.02,
      ),
    ];

    test('calculates subtotal and round-off without GST', () {
      final result = InvoiceCalculator.calculate(
        items: items,
        discountType: DiscountType.amount,
        discountValue: 0,
        gstMode: GstMode.none,
        gstRate: 0,
        applyRoundOff: true,
      );
      expect(result.subtotal, 41000.44);
      expect(result.roundOff, -0.44);
      expect(result.grandTotal, 41000.0);
    });

    test('splits CGST and SGST evenly for intra-state supply', () {
      final result = InvoiceCalculator.calculate(
        items: const [
          InvoiceItem(id: '1', name: 'Item', quantity: 1, rate: 1000),
        ],
        discountType: DiscountType.percentage,
        discountValue: 10,
        gstMode: GstMode.cgstSgst,
        gstRate: 18,
        applyRoundOff: false,
      );
      expect(result.discountAmount, 100);
      expect(result.taxableAmount, 900);
      expect(result.cgstAmount, 81);
      expect(result.sgstAmount, 81);
      expect(result.igstAmount, 0);
      expect(result.grandTotal, 1062);
    });
  });

  group('DocumentNumbering', () {
    test('increments sequential document numbers', () {
      final now = DateTime.now();
      const settings = AppSettings();
      final existing = [
        InvoiceDocument(
          id: 'a',
          type: DocumentType.invoice,
          documentNumber: 'INV-0001',
          documentDate: now,
          buyerName: 'Customer A',
          createdAt: now,
          updatedAt: now,
        ),
        InvoiceDocument(
          id: 'b',
          type: DocumentType.invoice,
          documentNumber: 'INV-0004',
          documentDate: now,
          buyerName: 'Customer B',
          createdAt: now,
          updatedAt: now,
        ),
      ];
      expect(
        DocumentNumbering.nextNumber(
          type: DocumentType.invoice,
          settings: settings,
          existing: existing,
        ),
        'INV-0005',
      );
      expect(
        DocumentNumbering.nextNumber(
          type: DocumentType.estimate,
          settings: settings,
          existing: existing,
        ),
        'EST-0001',
      );
    });
  });
}
