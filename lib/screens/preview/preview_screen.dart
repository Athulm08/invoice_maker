import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../models/models.dart';
import '../../providers/app_data_provider.dart';
import '../../services/amount_in_words.dart';
import '../../services/pdf_service.dart';
import '../../widgets/branding_image.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';
import '../invoice/invoice_form_screen.dart';

class PreviewScreen extends StatefulWidget {
  final String documentId;

  const PreviewScreen({super.key, required this.documentId});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _showPdfView = false;

  Future<void> _printPdf(
    InvoiceDocument doc,
    CompanyProfile company,
    AppSettings settings,
  ) async {
    await Printing.layoutPdf(
      name: '${doc.type.label}_${doc.documentNumber}.pdf',
      onLayout: (_) => PdfService.buildDocumentPdf(
        document: doc,
        company: company,
        settings: settings,
      ),
    );
  }

  Future<void> _sharePdf(
    InvoiceDocument doc,
    CompanyProfile company,
    AppSettings settings,
  ) async {
    final bytes = await PdfService.buildDocumentPdf(
      document: doc,
      company: company,
      settings: settings,
    );
    await Printing.sharePdf(
      bytes: bytes,
      filename: '${doc.type.label}_${doc.documentNumber}.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final doc = data.getInvoiceById(widget.documentId);

    if (doc == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Document Preview')),
        body: const EmptyStateView(
          icon: Icons.description_outlined,
          title: 'Document not found',
          message: 'This document may have been deleted.',
        ),
      );
    }

    final company = data.companyProfile;
    final settings = data.settings;

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.documentNumber),
        actions: [
          IconButton(
            tooltip: _showPdfView ? 'Card Preview' : 'A4 PDF Preview',
            onPressed: () => setState(() => _showPdfView = !_showPdfView),
            icon: Icon(
              _showPdfView
                  ? Icons.article_outlined
                  : Icons.picture_as_pdf_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => InvoiceFormScreen(existing: doc),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'duplicate') {
                final copy = await data.duplicateInvoice(doc);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Duplicated as ${copy.documentNumber}'),
                  ),
                );
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.preview,
                  arguments: copy.id,
                );
              } else if (value == 'convert') {
                final inv = await data.convertToInvoice(doc);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Converted to Invoice ${inv.documentNumber}'),
                  ),
                );
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.preview,
                  arguments: inv.id,
                );
              } else if (value == 'mark_paid') {
                await data.updateInvoiceStatus(doc.id, DocumentStatus.paid);
              } else if (value == 'mark_pending') {
                await data.updateInvoiceStatus(doc.id, DocumentStatus.pending);
              } else if (value == 'delete') {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Delete ${doc.type.label}?',
                  message: 'Permanently delete ${doc.documentNumber}?',
                );
                if (ok && context.mounted) {
                  await data.deleteInvoice(doc.id);
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => [
              if (doc.type != DocumentType.invoice)
                const PopupMenuItem(
                  value: 'convert',
                  child: Row(
                    children: [
                      Icon(Icons.transform, size: 18),
                      SizedBox(width: 8),
                      Text('Convert to Invoice'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    Icon(Icons.copy_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Duplicate'),
                  ],
                ),
              ),
              if (doc.status != DocumentStatus.paid)
                const PopupMenuItem(
                  value: 'mark_paid',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 18),
                      SizedBox(width: 8),
                      Text('Mark as Paid'),
                    ],
                  ),
                )
              else
                const PopupMenuItem(
                  value: 'mark_pending',
                  child: Row(
                    children: [
                      Icon(Icons.pending_outlined, size: 18),
                      SizedBox(width: 8),
                      Text('Mark as Pending'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppConstants.errorColor,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Delete',
                      style: TextStyle(color: AppConstants.errorColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppConstants.borderColor)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _printPdf(doc, company, settings),
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('Print / Save PDF'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _sharePdf(doc, company, settings),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Share PDF'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: _showPdfView
          ? PdfPreview(
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              pdfFileName: '${doc.type.label}_${doc.documentNumber}.pdf',
              build: (_) => PdfService.buildDocumentPdf(
                document: doc,
                company: company,
                settings: settings,
              ),
            )
          : _buildPaperPreview(doc, company, settings),
    );
  }

  Widget _buildPaperPreview(
    InvoiceDocument doc,
    CompanyProfile company,
    AppSettings settings,
  ) {
    final sym = settings.currencySymbol;
    final dateFmt = settings.dateFormat;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppConstants.borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner Heading
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        doc.type.pdfHeading,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DocTypeChip(type: doc.type),
                    StatusBadge(status: doc.status),
                  ],
                ),
                const SizedBox(height: 12),

                // Company Header
                Column(
                  children: [
                    BrandingImageBox(
                      base64Data: company.logoBase64,
                      placeholderLabel: 'COMPANY LOGO',
                      placeholderIcon: Icons.business_outlined,
                      width: 96,
                      height: 68,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      company.name.isNotEmpty
                          ? company.name.toUpperCase()
                          : 'COMPANY NAME',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    if (company.fullAddress.isNotEmpty)
                      Text(
                        company.fullAddress,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppConstants.textPrimary,
                        ),
                      ),
                    if (company.email.isNotEmpty || company.phone.isNotEmpty)
                      Text(
                        [
                          if (company.email.isNotEmpty) company.email,
                          if (company.phone.isNotEmpty) company.phone,
                        ].join('  •  '),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Meta box
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppConstants.borderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      _kv(doc.type.numberLabel, doc.documentNumber),
                      _kv('Date', AppFormatters.date(doc.documentDate, dateFmt)),
                      if (company.gstin.isNotEmpty) _kv('GSTIN/UIN', company.gstin),
                      if (company.stateWithCode.isNotEmpty)
                        _kv('State & Code', company.stateWithCode),
                      if (doc.poNumber.isNotEmpty) _kv('PO Number', doc.poNumber),
                      if (doc.poDate != null)
                        _kv('PO Date', AppFormatters.date(doc.poDate!, dateFmt)),
                      if (doc.destination.isNotEmpty)
                        _kv('Destination', doc.destination),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Buyer box
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppConstants.surfaceColor,
                    border: Border.all(color: AppConstants.borderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BUYER DETAILS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppConstants.primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doc.buyerName,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (doc.buyerFullAddress.isNotEmpty)
                        Text(
                          doc.buyerFullAddress,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      if (doc.buyerGstin.isNotEmpty)
                        Text(
                          'GSTIN: ${doc.buyerGstin}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                      if (doc.contactNumber.isNotEmpty ||
                          doc.buyerPhone.isNotEmpty)
                        Text(
                          'Phone: ${doc.contactNumber.isNotEmpty ? doc.contactNumber : doc.buyerPhone}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Line items table
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 36,
                    dataRowMinHeight: 38,
                    dataRowMaxHeight: 64,
                    horizontalMargin: 10,
                    columnSpacing: 16,
                    headingRowColor: WidgetStateProperty.all(
                      AppConstants.primaryColor.withValues(alpha: 0.08),
                    ),
                    columns: const [
                      DataColumn(label: Text('Sl')),
                      DataColumn(label: Text('Description')),
                      DataColumn(label: Text('HSN')),
                      DataColumn(label: Text('Qty'), numeric: true),
                      DataColumn(label: Text('Rate'), numeric: true),
                      DataColumn(label: Text('Amount'), numeric: true),
                    ],
                    rows: doc.items.asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value;
                      return DataRow(
                        cells: [
                          DataCell(Text('${i + 1}')),
                          DataCell(
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  if (item.description.isNotEmpty)
                                    Text(
                                      item.description,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppConstants.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(Text(item.hsnSac.isEmpty ? '—' : item.hsnSac)),
                          DataCell(Text('${AppFormatters.number(item.quantity)} ${item.unit}')),
                          DataCell(Text(AppFormatters.currency(item.rate, symbol: sym))),
                          DataCell(
                            Text(
                              AppFormatters.currency(item.amount, symbol: sym),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Financial summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppConstants.borderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _kv('Subtotal', AppFormatters.currency(doc.subtotal, symbol: sym)),
                      if (doc.discountAmount > 0)
                        _kv(
                          'Discount',
                          '- ${AppFormatters.currency(doc.discountAmount, symbol: sym)}',
                        ),
                      if (doc.cgstAmount > 0)
                        _kv(
                          'CGST (${AppFormatters.number(doc.gstRate / 2)}%)',
                          AppFormatters.currency(doc.cgstAmount, symbol: sym),
                        ),
                      if (doc.sgstAmount > 0)
                        _kv(
                          'SGST (${AppFormatters.number(doc.gstRate / 2)}%)',
                          AppFormatters.currency(doc.sgstAmount, symbol: sym),
                        ),
                      if (doc.igstAmount > 0)
                        _kv(
                          'IGST (${AppFormatters.number(doc.gstRate)}%)',
                          AppFormatters.currency(doc.igstAmount, symbol: sym),
                        ),
                      if (doc.applyRoundOff)
                        _kv(
                          'Round Off',
                          '${doc.roundOff >= 0 ? '' : '- '}${AppFormatters.currency(doc.roundOff.abs(), symbol: sym)}',
                        ),
                      const Divider(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'GRAND TOTAL',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                          Text(
                            AppFormatters.currency(doc.grandTotal, symbol: sym),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'AMOUNT CHARGEABLE IN WORDS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                      Text(
                        AmountInWords.convert(doc.grandTotal),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Specifications
                if (settings.showSpecifications && doc.specifications.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppConstants.borderColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MATERIAL SPECIFICATIONS & TERMS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...doc.specifications.map((s) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2.5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 115,
                                    child: Text(
                                      s.specification,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      s.details,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Bank & Signatory
                if (settings.showBankDetails || settings.showSignature || settings.showSeal)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (settings.showBankDetails)
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(color: AppConstants.borderColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'BANK DETAILS',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppConstants.primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _kv('Bank', company.bankName.isEmpty ? '—' : company.bankName),
                                _kv('A/C No.', company.accountNumber.isEmpty ? '—' : company.accountNumber),
                                _kv('Branch', company.branch.isEmpty ? '—' : company.branch),
                                _kv('IFSC', company.ifsc.isEmpty ? '—' : company.ifsc),
                              ],
                            ),
                          ),
                        ),
                      if (settings.showBankDetails) const SizedBox(width: 10),
                      Expanded(
                        flex: 5,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppConstants.borderColor),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'For ${company.name.isNotEmpty ? company.name : 'Company'}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (settings.showSeal)
                                    Expanded(
                                      child: BrandingImageBox(
                                        base64Data: company.sealBase64,
                                        placeholderLabel: 'Seal',
                                        placeholderIcon: Icons.verified_outlined,
                                        height: 54,
                                        width: 54,
                                      ),
                                    ),
                                  if (settings.showSeal && settings.showSignature)
                                    const SizedBox(width: 6),
                                  if (settings.showSignature)
                                    Expanded(
                                      child: BrandingImageBox(
                                        base64Data: company.signatureBase64,
                                        placeholderLabel: 'Signature',
                                        placeholderIcon: Icons.draw_outlined,
                                        height: 54,
                                        width: 72,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Authorized Signatory',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => setState(() => _showPdfView = true),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Switch to exact A4 PDF preview'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
