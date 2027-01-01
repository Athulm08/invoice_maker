import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/models.dart';
import 'amount_in_words.dart';

class PdfService {
  static String _safeCurrencySymbol(String symbol) {
    // Built-in PDF Helvetica lacks the Unicode '₹' glyph; map to 'Rs.' so PDFs
    // render cleanly offline without missing-glyph boxes.
    if (symbol.trim() == '₹') return 'Rs. ';
    return symbol.endsWith(' ') ? symbol : '$symbol ';
  }

  static String _money(double value, String symbol) {
    final fmt = NumberFormat.currency(
      locale: 'en_IN',
      symbol: _safeCurrencySymbol(symbol),
      decimalDigits: 2,
    );
    return fmt.format(value);
  }

  static String _qty(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  static String _fmtDate(DateTime date, String pattern) {
    try {
      return DateFormat(pattern).format(date);
    } catch (_) {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  static Future<Uint8List> buildDocumentPdf({
    required InvoiceDocument document,
    required CompanyProfile company,
    required AppSettings settings,
  }) async {
    final pdf = pw.Document(
      title: '${document.type.label} ${document.documentNumber}',
      author: company.name.isNotEmpty ? company.name : 'Invoice Maker',
    );

    final pageFormat =
        settings.pageSize == 'Letter' ? PdfPageFormat.letter : PdfPageFormat.a4;

    final primary = PdfColor.fromHex('#1E3A8A');
    final lightBg = PdfColor.fromHex('#F1F5F9');
    final border = PdfColor.fromHex('#CBD5E1');
    final darkText = PdfColor.fromHex('#0F172A');
    final mutedText = PdfColor.fromHex('#475569');

    final logoBytes = company.logoBytes;
    final sigBytes = settings.showSignature ? company.signatureBytes : null;
    final sealBytes = settings.showSeal ? company.sealBytes : null;

    final logoImage = logoBytes != null ? pw.MemoryImage(logoBytes) : null;
    final sigImage = sigBytes != null ? pw.MemoryImage(sigBytes) : null;
    final sealImage = sealBytes != null ? pw.MemoryImage(sealBytes) : null;

    final sym = settings.currencySymbol;
    final dateFmt = settings.dateFormat;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 28),
        footer: (context) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: border, width: 0.6)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  settings.footerText.trim().isNotEmpty
                      ? settings.footerText.trim()
                      : 'Computer generated document',
                  style: pw.TextStyle(fontSize: 8, color: mutedText),
                ),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: pw.TextStyle(
                  fontSize: 8,
                  color: mutedText,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        build: (context) => [
          // Top Document Heading
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            decoration: pw.BoxDecoration(
              color: primary,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
            ),
            alignment: pw.Alignment.center,
            child: pw.Text(
              document.type.pdfHeading,
              style: pw.TextStyle(
                color: PdfColors.white,
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          pw.SizedBox(height: 10),

          // Company Header with configurable logo position
          _buildCompanyHeader(
            company: company,
            logoImage: logoImage,
            logoPosition: settings.logoPosition,
            border: border,
            darkText: darkText,
            mutedText: mutedText,
            primary: primary,
          ),
          pw.SizedBox(height: 10),

          // Document Meta Grid
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: border, width: 0.8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border(
                        right: pw.BorderSide(color: border, width: 0.8),
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _metaRow(document.type.numberLabel, document.documentNumber, mutedText, darkText),
                        _metaRow('Date', _fmtDate(document.documentDate, dateFmt), mutedText, darkText),
                        _metaRow(
                          'GSTIN / UIN',
                          company.gstin.isNotEmpty ? company.gstin : '-',
                          mutedText,
                          darkText,
                        ),
                      ],
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _metaRow(
                          'State & Code',
                          company.stateWithCode.isNotEmpty
                              ? company.stateWithCode
                              : (document.buyerStateWithCode.isNotEmpty
                                  ? document.buyerStateWithCode
                                  : '-'),
                          mutedText,
                          darkText,
                        ),
                        _metaRow(
                          'PO No. / Date',
                          [
                            if (document.poNumber.isNotEmpty) document.poNumber,
                            if (document.poDate != null)
                              _fmtDate(document.poDate!, dateFmt),
                          ].join(' | ').ifEmpty('-'),
                          mutedText,
                          darkText,
                        ),
                        _metaRow(
                          'Destination',
                          document.destination.isNotEmpty
                              ? document.destination
                              : '-',
                          mutedText,
                          darkText,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Buyer Details
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border(
                left: pw.BorderSide(color: border, width: 0.8),
                right: pw.BorderSide(color: border, width: 0.8),
                bottom: pw.BorderSide(color: border, width: 0.8),
              ),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'BUYER DETAILS',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontWeight: pw.FontWeight.bold,
                    color: primary,
                    letterSpacing: 0.6,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  document.buyerName.isNotEmpty ? document.buyerName : '-',
                  style: pw.TextStyle(
                    fontSize: 10.5,
                    fontWeight: pw.FontWeight.bold,
                    color: darkText,
                  ),
                ),
                if (document.buyerFullAddress.isNotEmpty)
                  pw.Text(
                    document.buyerFullAddress,
                    style: pw.TextStyle(fontSize: 8.5, color: darkText),
                  ),
                pw.SizedBox(height: 3),
                pw.Wrap(
                  spacing: 14,
                  runSpacing: 2,
                  children: [
                    if (document.contactNumber.isNotEmpty ||
                        document.buyerPhone.isNotEmpty)
                      pw.Text(
                        'Phone: ${document.contactNumber.isNotEmpty ? document.contactNumber : document.buyerPhone}',
                        style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                      ),
                    if (document.buyerEmail.isNotEmpty)
                      pw.Text(
                        'Email: ${document.buyerEmail}',
                        style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                      ),
                    if (document.buyerGstin.isNotEmpty)
                      pw.Text(
                        'GSTIN: ${document.buyerGstin}',
                        style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                      ),
                    if (document.buyerStateWithCode.isNotEmpty)
                      pw.Text(
                        'State: ${document.buyerStateWithCode}',
                        style: pw.TextStyle(fontSize: 8.5, color: mutedText),
                      ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),

          // Product Table
          _buildProductTable(
            document: document,
            symbol: sym,
            primary: primary,
            lightBg: lightBg,
            border: border,
            darkText: darkText,
            mutedText: mutedText,
          ),
          pw.SizedBox(height: 8),

          // Amount in Words + Financial Summary
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: border, width: 0.8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 6,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'AMOUNT CHARGEABLE (IN WORDS)',
                          style: pw.TextStyle(
                            fontSize: 8,
                            fontWeight: pw.FontWeight.bold,
                            color: primary,
                            letterSpacing: 0.4,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          AmountInWords.convert(document.grandTotal),
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                            color: darkText,
                          ),
                        ),
                        if (document.notes.trim().isNotEmpty) ...[
                          pw.SizedBox(height: 8),
                          pw.Text(
                            'NOTES',
                            style: pw.TextStyle(
                              fontSize: 7.5,
                              fontWeight: pw.FontWeight.bold,
                              color: mutedText,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            document.notes.trim(),
                            style: pw.TextStyle(fontSize: 8, color: mutedText),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                pw.Container(width: 0.8, color: border, height: 108),
                pw.Expanded(
                  flex: 5,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: _buildSummaryColumn(
                      document: document,
                      sym: sym,
                      primary: primary,
                      darkText: darkText,
                      mutedText: mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Material Specifications & Terms
          if (settings.showSpecifications &&
              document.specifications.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              color: lightBg,
              child: pw.Text(
                'MATERIAL SPECIFICATIONS AND TERMS',
                style: pw.TextStyle(
                  fontSize: 8.5,
                  fontWeight: pw.FontWeight.bold,
                  color: primary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            pw.Table(
              border: pw.TableBorder.all(color: border, width: 0.7),
              columnWidths: const {
                0: pw.FlexColumnWidth(2.2),
                1: pw.FlexColumnWidth(5.8),
              },
              children: document.specifications.map((spec) {
                return pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      child: pw.Text(
                        spec.specification,
                        style: pw.TextStyle(
                          fontSize: 8.2,
                          fontWeight: pw.FontWeight.bold,
                          color: darkText,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      child: pw.Text(
                        spec.details,
                        style: pw.TextStyle(fontSize: 8.2, color: darkText),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],

          pw.SizedBox(height: 10),

          // Bank Details + Declaration + Authorized Signatory
          pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: border, width: 0.8),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 6,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (settings.showBankDetails) ...[
                          pw.Text(
                            'BANK DETAILS',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                          pw.SizedBox(height: 3),
                          _metaRow('Bank Name', company.bankName.ifEmpty('-'), mutedText, darkText),
                          if (company.accountHolderName.isNotEmpty)
                            _metaRow('A/C Name', company.accountHolderName, mutedText, darkText),
                          _metaRow('A/C No.', company.accountNumber.ifEmpty('-'), mutedText, darkText),
                          _metaRow('Branch', company.branch.ifEmpty('-'), mutedText, darkText),
                          _metaRow('IFSC Code', company.ifsc.ifEmpty('-'), mutedText, darkText),
                        ],
                        if (settings.showBankDetails && settings.showDeclaration)
                          pw.SizedBox(height: 8),
                        if (settings.showDeclaration) ...[
                          pw.Text(
                            'DECLARATION',
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            company.declaration.trim().isNotEmpty
                                ? company.declaration.trim()
                                : 'We declare that all particulars are true and correct.',
                            style: pw.TextStyle(
                              fontSize: 7.5,
                              color: mutedText,
                              lineSpacing: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                pw.Container(width: 0.8, color: border, height: 112),
                pw.Expanded(
                  flex: 4,
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'For ${company.name.isNotEmpty ? company.name : 'Company Name'}',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: darkText,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.SizedBox(
                          height: 52,
                          child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.center,
                            crossAxisAlignment: pw.CrossAxisAlignment.center,
                            children: [
                              if (sealImage != null)
                                pw.Padding(
                                  padding: const pw.EdgeInsets.only(right: 6),
                                  child: pw.Image(sealImage, height: 46, width: 46, fit: pw.BoxFit.contain),
                                ),
                              if (sigImage != null)
                                pw.Image(sigImage, height: 42, width: 90, fit: pw.BoxFit.contain)
                              else if (sealImage == null)
                                pw.Container(
                                  width: 100,
                                  height: 40,
                                  alignment: pw.Alignment.center,
                                  decoration: pw.BoxDecoration(
                                    border: pw.Border.all(
                                      color: border,
                                      width: 0.6,
                                      style: pw.BorderStyle.dashed,
                                    ),
                                  ),
                                  child: pw.Text(
                                    'Signature / Seal',
                                    style: pw.TextStyle(
                                      fontSize: 7,
                                      color: mutedText,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          width: double.infinity,
                          decoration: pw.BoxDecoration(
                            border: pw.Border(
                              top: pw.BorderSide(color: border, width: 0.6),
                            ),
                          ),
                          padding: const pw.EdgeInsets.only(top: 3),
                          child: pw.Text(
                            company.authorizedSignatory.isNotEmpty
                                ? 'Authorized Signatory\n(${company.authorizedSignatory})'
                                : 'Authorized Signatory',
                            textAlign: pw.TextAlign.center,
                            style: pw.TextStyle(
                              fontSize: 8,
                              fontWeight: pw.FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildCompanyHeader({
    required CompanyProfile company,
    required pw.MemoryImage? logoImage,
    required LogoPosition logoPosition,
    required PdfColor border,
    required PdfColor darkText,
    required PdfColor mutedText,
    required PdfColor primary,
  }) {
    final logoBox = logoImage != null
        ? pw.Container(
            width: 68,
            height: 60,
            child: pw.Image(logoImage, fit: pw.BoxFit.contain),
          )
        : pw.Container(
            width: 64,
            height: 52,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(
                color: border,
                width: 0.8,
                style: pw.BorderStyle.dashed,
              ),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
            ),
            child: pw.Text(
              'COMPANY\nLOGO',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 7,
                color: mutedText,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          );

    final textAlign = logoPosition == LogoPosition.center
        ? pw.TextAlign.center
        : logoPosition == LogoPosition.right
            ? pw.TextAlign.left
            : pw.TextAlign.left;
    final crossAlign = logoPosition == LogoPosition.center
        ? pw.CrossAxisAlignment.center
        : pw.CrossAxisAlignment.start;

    final infoColumn = pw.Column(
      crossAxisAlignment: crossAlign,
      children: [
        pw.Text(
          company.name.isNotEmpty ? company.name.toUpperCase() : 'COMPANY NAME',
          textAlign: textAlign,
          style: pw.TextStyle(
            fontSize: 15,
            fontWeight: pw.FontWeight.bold,
            color: primary,
            letterSpacing: 0.4,
          ),
        ),
        if (company.tagline.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            company.tagline,
            textAlign: textAlign,
            style: pw.TextStyle(fontSize: 8.5, color: mutedText),
          ),
        ],
        if (company.fullAddress.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(
            company.fullAddress,
            textAlign: textAlign,
            style: pw.TextStyle(fontSize: 8.5, color: darkText),
          ),
        ],
        pw.SizedBox(height: 2),
        pw.Text(
          [
            if (company.email.isNotEmpty) 'Email: ${company.email}',
            if (company.phone.isNotEmpty) 'Ph: ${company.phone}',
          ].join('  |  ').ifEmpty('Email / Phone'),
          textAlign: textAlign,
          style: pw.TextStyle(fontSize: 8.2, color: mutedText),
        ),
      ],
    );

    if (logoPosition == LogoPosition.center) {
      return pw.Column(
        children: [
          logoBox,
          pw.SizedBox(height: 6),
          infoColumn,
        ],
      );
    }

    if (logoPosition == LogoPosition.right) {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(child: infoColumn),
          pw.SizedBox(width: 12),
          logoBox,
        ],
      );
    }

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        logoBox,
        pw.SizedBox(width: 12),
        pw.Expanded(child: infoColumn),
      ],
    );
  }

  static pw.Widget _metaRow(
    String label,
    String value,
    PdfColor mutedText,
    PdfColor darkText,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 68,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: mutedText,
              ),
            ),
          ),
          pw.Text(': ', style: pw.TextStyle(fontSize: 8, color: mutedText)),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 8.2,
                fontWeight: pw.FontWeight.bold,
                color: darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildProductTable({
    required InvoiceDocument document,
    required String symbol,
    required PdfColor primary,
    required PdfColor lightBg,
    required PdfColor border,
    required PdfColor darkText,
    required PdfColor mutedText,
  }) {
    const colWidths = <int, pw.TableColumnWidth>{
      0: pw.FixedColumnWidth(26),
      1: pw.FlexColumnWidth(4.0),
      2: pw.FixedColumnWidth(50),
      3: pw.FixedColumnWidth(40),
      4: pw.FixedColumnWidth(38),
      5: pw.FixedColumnWidth(68),
      6: pw.FixedColumnWidth(76),
    };

    pw.Widget headerCell(String text, {pw.Alignment align = pw.Alignment.centerLeft}) {
      return pw.Container(
        alignment: align,
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            color: PdfColors.white,
            fontSize: 8.2,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      );
    }

    pw.Widget dataCell(
      String text, {
      pw.Alignment align = pw.Alignment.centerLeft,
      bool bold = false,
      String? subtext,
    }) {
      return pw.Container(
        alignment: align,
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        child: pw.Column(
          crossAxisAlignment: align == pw.Alignment.centerRight
              ? pw.CrossAxisAlignment.end
              : align == pw.Alignment.center
                  ? pw.CrossAxisAlignment.center
                  : pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              text,
              style: pw.TextStyle(
                fontSize: 8.3,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: darkText,
              ),
            ),
            if (subtext != null && subtext.trim().isNotEmpty)
              pw.Text(
                subtext.trim(),
                style: pw.TextStyle(fontSize: 7.2, color: mutedText),
              ),
          ],
        ),
      );
    }

    return pw.Table(
      border: pw.TableBorder.all(color: border, width: 0.7),
      columnWidths: colWidths,
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: primary),
          children: [
            headerCell('Sl', align: pw.Alignment.center),
            headerCell('Description of Goods / Services'),
            headerCell('HSN/SAC', align: pw.Alignment.center),
            headerCell('Qty', align: pw.Alignment.centerRight),
            headerCell('Unit', align: pw.Alignment.center),
            headerCell('Rate', align: pw.Alignment.centerRight),
            headerCell('Amount', align: pw.Alignment.centerRight),
          ],
        ),
        ...document.items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return pw.TableRow(
            decoration: idx.isOdd ? pw.BoxDecoration(color: lightBg) : null,
            children: [
              dataCell('${idx + 1}', align: pw.Alignment.center),
              dataCell(
                item.name.isNotEmpty ? item.name : item.description,
                bold: true,
                subtext: item.name.isNotEmpty ? item.description : null,
              ),
              dataCell(
                item.hsnSac.isNotEmpty ? item.hsnSac : '-',
                align: pw.Alignment.center,
              ),
              dataCell(_qty(item.quantity), align: pw.Alignment.centerRight),
              dataCell(item.unit, align: pw.Alignment.center),
              dataCell(_money(item.rate, symbol), align: pw.Alignment.centerRight),
              dataCell(
                _money(item.amount, symbol),
                align: pw.Alignment.centerRight,
                bold: true,
              ),
            ],
          );
        }),
        if (document.items.isEmpty)
          pw.TableRow(
            children: [
              dataCell('-', align: pw.Alignment.center),
              dataCell('No line items added'),
              dataCell('-'),
              dataCell('0', align: pw.Alignment.centerRight),
              dataCell('-', align: pw.Alignment.center),
              dataCell(_money(0, symbol), align: pw.Alignment.centerRight),
              dataCell(_money(0, symbol), align: pw.Alignment.centerRight),
            ],
          ),
      ],
    );
  }

  static pw.Widget _buildSummaryColumn({
    required InvoiceDocument document,
    required String sym,
    required PdfColor primary,
    required PdfColor darkText,
    required PdfColor mutedText,
  }) {
    pw.Widget row(String label, String value, {bool bold = false, PdfColor? color, double size = 8.4}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: size,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: color ?? (bold ? darkText : mutedText),
              ),
            ),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: size,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: color ?? darkText,
              ),
            ),
          ],
        ),
      );
    }

    final halfRate = (document.gstRate / 2).toStringAsFixed(
      document.gstRate % 2 == 0 ? 0 : 1,
    );
    final fullRate = document.gstRate.toStringAsFixed(
      document.gstRate % 1 == 0 ? 0 : 1,
    );

    return pw.Column(
      children: [
        row('Subtotal', _money(document.subtotal, sym)),
        if (document.discountAmount > 0)
          row(
            document.discountType == DiscountType.percentage
                ? 'Discount (${_qty(document.discountValue)}%)'
                : 'Discount',
            '- ${_money(document.discountAmount, sym)}',
          ),
        if (document.gstMode == GstMode.cgstSgst && document.gstRate > 0) ...[
          row('Taxable Value', _money(document.taxableAmount, sym)),
          row('CGST ($halfRate%)', _money(document.cgstAmount, sym)),
          row('SGST ($halfRate%)', _money(document.sgstAmount, sym)),
        ],
        if (document.gstMode == GstMode.igst && document.gstRate > 0) ...[
          row('Taxable Value', _money(document.taxableAmount, sym)),
          row('IGST ($fullRate%)', _money(document.igstAmount, sym)),
        ],
        if (document.applyRoundOff)
          row(
            'Round Off',
            '${document.roundOff >= 0 ? '' : '- '}${_money(document.roundOff.abs(), sym)}',
          ),
        pw.Divider(height: 8, thickness: 0.9, color: primary),
        row(
          'GRAND TOTAL',
          _money(document.grandTotal, sym),
          bold: true,
          color: primary,
          size: 10,
        ),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}
