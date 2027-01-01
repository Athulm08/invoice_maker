import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../models/models.dart';
import '../../providers/app_data_provider.dart';
import '../../services/pdf_service.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';
import '../invoice/invoice_form_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  DocumentType? _typeFilter;
  DocumentStatus? _statusFilter;
  String _sortBy = 'date_desc';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<InvoiceDocument> _filtered(List<InvoiceDocument> source) {
    final q = _query.trim().toLowerCase();
    final list = source.where((doc) {
      if (_typeFilter != null && doc.type != _typeFilter) return false;
      if (_statusFilter != null && doc.status != _statusFilter) return false;
      if (q.isEmpty) return true;
      return doc.documentNumber.toLowerCase().contains(q) ||
          doc.buyerName.toLowerCase().contains(q) ||
          doc.destination.toLowerCase().contains(q) ||
          doc.items.any((i) => i.name.toLowerCase().contains(q));
    }).toList();

    switch (_sortBy) {
      case 'date_asc':
        list.sort((a, b) => a.documentDate.compareTo(b.documentDate));
        break;
      case 'amount_desc':
        list.sort((a, b) => b.grandTotal.compareTo(a.grandTotal));
        break;
      case 'amount_asc':
        list.sort((a, b) => a.grandTotal.compareTo(b.grandTotal));
        break;
      case 'number':
        list.sort((a, b) => a.documentNumber.compareTo(b.documentNumber));
        break;
      default:
        list.sort((a, b) => b.documentDate.compareTo(a.documentDate));
    }
    return list;
  }

  Future<void> _printDoc(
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

  Future<void> _shareDoc(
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
    final sym = data.settings.currencySymbol;
    final dateFmt = data.settings.dateFormat;
    final docs = _filtered(data.invoices);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort by',
            icon: const Icon(Icons.sort),
            onSelected: (v) => setState(() => _sortBy = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'date_desc', child: Text('Newest First')),
              PopupMenuItem(value: 'date_asc', child: Text('Oldest First')),
              PopupMenuItem(value: 'amount_desc', child: Text('Highest Amount')),
              PopupMenuItem(value: 'amount_asc', child: Text('Lowest Amount')),
              PopupMenuItem(value: 'number', child: Text('Document Number')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'history_create_fab',
        tooltip: 'Create new document',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InvoiceFormScreen(
              initialType: _typeFilter ?? DocumentType.invoice,
            ),
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search number, customer, item, destination...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          // Type filter chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _typeFilter == null,
                  onSelected: (_) => setState(() => _typeFilter = null),
                ),
                const SizedBox(width: 8),
                ...DocumentType.values.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(t.label),
                      selected: _typeFilter == t,
                      onSelected: (_) => setState(
                        () => _typeFilter = _typeFilter == t ? null : t,
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 16, indent: 8, endIndent: 8),
                ...DocumentStatus.values.map(
                  (st) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(st.label),
                      selected: _statusFilter == st,
                      onSelected: (_) => setState(
                        () => _statusFilter = _statusFilter == st ? null : st,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: docs.isEmpty
                ? EmptyStateView(
                    icon: Icons.history,
                    title: data.invoices.isEmpty
                        ? 'No documents yet'
                        : 'No matching documents',
                    message: data.invoices.isEmpty
                        ? 'Generated invoices, estimates, and quotations will appear here.'
                        : 'Clear your filters or try another search term.',
                    actionLabel: data.invoices.isEmpty ? 'Create Invoice' : null,
                    onAction: data.invoices.isEmpty
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const InvoiceFormScreen(),
                              ),
                            )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: docs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final doc = docs[idx];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.preview,
                                  arguments: doc.id,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                doc.documentNumber,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 15,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              DocTypeChip(type: doc.type),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            doc.buyerName,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppConstants.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${AppFormatters.date(doc.documentDate, dateFmt)}  •  ${doc.items.length} item${doc.items.length == 1 ? '' : 's'}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppConstants.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          AppFormatters.currency(
                                            doc.grandTotal,
                                            symbol: sym,
                                          ),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 15,
                                            color: AppConstants.primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        StatusBadge(status: doc.status),
                                      ],
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (action) =>
                                          _handleAction(context, data, doc, action),
                                      itemBuilder: (_) => [
                                        const PopupMenuItem(
                                          value: 'view',
                                          child: Text('Preview'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'duplicate',
                                          child: Text('Duplicate'),
                                        ),
                                        if (doc.type != DocumentType.invoice)
                                          const PopupMenuItem(
                                            value: 'convert',
                                            child: Text('Convert to Invoice'),
                                          ),
                                        const PopupMenuItem(
                                          value: 'print',
                                          child: Text('Print / Save PDF'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'share',
                                          child: Text('Share PDF'),
                                        ),
                                        if (doc.status != DocumentStatus.paid)
                                          const PopupMenuItem(
                                            value: 'paid',
                                            child: Text('Mark as Paid'),
                                          ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: AppConstants.errorColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Divider(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  _miniAction(
                                    Icons.edit_outlined,
                                    'Edit',
                                    () => _handleAction(context, data, doc, 'edit'),
                                  ),
                                  _miniAction(
                                    Icons.copy_outlined,
                                    'Duplicate',
                                    () => _handleAction(
                                        context, data, doc, 'duplicate'),
                                  ),
                                  _miniAction(
                                    Icons.print_outlined,
                                    'Print',
                                    () =>
                                        _handleAction(context, data, doc, 'print'),
                                  ),
                                  _miniAction(
                                    Icons.share_outlined,
                                    'Share',
                                    () =>
                                        _handleAction(context, data, doc, 'share'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _miniAction(IconData icon, String label, VoidCallback onTap) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      icon: Icon(icon, size: 15),
      label: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Future<void> _handleAction(
    BuildContext context,
    AppDataProvider data,
    InvoiceDocument doc,
    String action,
  ) async {
    switch (action) {
      case 'view':
        await Navigator.pushNamed(context, AppRoutes.preview, arguments: doc.id);
        break;
      case 'edit':
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InvoiceFormScreen(existing: doc),
          ),
        );
        break;
      case 'duplicate':
        final copy = await data.duplicateInvoice(doc);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Duplicated as ${copy.documentNumber}')),
        );
        break;
      case 'convert':
        final inv = await data.convertToInvoice(doc);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Converted to ${inv.documentNumber}')),
        );
        break;
      case 'print':
        await _printDoc(doc, data.companyProfile, data.settings);
        break;
      case 'share':
        await _shareDoc(doc, data.companyProfile, data.settings);
        break;
      case 'paid':
        await data.updateInvoiceStatus(doc.id, DocumentStatus.paid);
        break;
      case 'delete':
        final ok = await showConfirmDialog(
          context,
          title: 'Delete ${doc.type.label}?',
          message: 'Delete ${doc.documentNumber} permanently?',
        );
        if (ok && context.mounted) {
          await data.deleteInvoice(doc.id);
        }
        break;
    }
  }
}
