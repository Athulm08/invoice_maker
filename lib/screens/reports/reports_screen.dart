import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final sym = data.settings.currencySymbol;
    final months = data.lastSixMonthsSales;
    final maxMonth = months.fold<double>(
      1,
      (m, p) => p.total > m ? p.total : m,
    );
    final topCustomers = data.topCustomers;

    return Scaffold(
      appBar: AppBar(title: const Text('Sales & Pending Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Financial Overview
          SectionCard(
            title: 'Revenue Summary',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _metric(
                        'Total Billed',
                        AppFormatters.currency(data.totalSalesAmount, symbol: sym),
                        AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _metric(
                        'Collected',
                        AppFormatters.currency(
                          data.totalCollectedAmount,
                          symbol: sym,
                        ),
                        AppConstants.successColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _metric(
                        'Pending Dues',
                        AppFormatters.currency(
                          data.totalPendingAmount,
                          symbol: sym,
                        ),
                        AppConstants.warningColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _metric(
                        'Quotes Pipeline',
                        AppFormatters.currency(
                          data.totalEstimatedPipeline,
                          symbol: sym,
                        ),
                        AppConstants.accentColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Monthly Bar Chart
          SectionCard(
            title: 'Last 6 Months Sales',
            subtitle: 'Invoices only (excluding cancelled)',
            child: SizedBox(
              height: 170,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: months.map((point) {
                  final factor = point.total <= 0 ? 0.0 : (point.total / maxMonth);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            point.total > 0
                                ? AppFormatters.compactCurrency(
                                    point.total,
                                    symbol: '',
                                  )
                                : '0',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 112 * factor + (point.total > 0 ? 6 : 2),
                            decoration: BoxDecoration(
                              color: point.total > 0
                                  ? AppConstants.primaryColor
                                  : AppConstants.borderColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            point.label,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Document Counts & GST Summary
          SectionCard(
            title: 'Tax Summary (GST)',
            subtitle: 'Aggregated across active invoices',
            child: Column(
              children: [
                _row('CGST Collected', AppFormatters.currency(data.totalCgst, symbol: sym)),
                _row('SGST Collected', AppFormatters.currency(data.totalSgst, symbol: sym)),
                _row('IGST Collected', AppFormatters.currency(data.totalIgst, symbol: sym)),
                const Divider(height: 14),
                _row(
                  'Total GST',
                  AppFormatters.currency(
                    data.totalCgst + data.totalSgst + data.totalIgst,
                    symbol: sym,
                  ),
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Document Breakdown
          SectionCard(
            title: 'Document Breakdown',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _countBadge('Invoices', data.totalInvoicesCount, AppConstants.primaryColor),
                _countBadge('Estimates', data.totalEstimatesCount, AppConstants.accentColor),
                _countBadge('Quotations', data.totalQuotationsCount, const Color(0xFF7C3AED)),
                _countBadge('Customers', data.customers.length, AppConstants.successColor),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Top Customers
          SectionCard(
            title: 'Top Customers',
            child: topCustomers.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Create invoices to view customer-wise sales rankings.',
                      style: TextStyle(color: AppConstants.textSecondary),
                    ),
                  )
                : Column(
                    children: topCustomers.map((c) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              AppConstants.primaryColor.withValues(alpha: 0.1),
                          foregroundColor: AppConstants.primaryColor,
                          child: Text(
                            c.customerName[0].toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(
                          c.customerName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${c.documentCount} invoice${c.documentCount == 1 ? '' : 's'}'
                          '${c.pendingAmount > 0 ? ' • Pending: ${AppFormatters.currency(c.pendingAmount, symbol: sym)}' : ''}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          AppFormatters.currency(c.totalAmount, symbol: sym),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppConstants.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? AppConstants.textPrimary : AppConstants.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppConstants.primaryColor : AppConstants.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _countBadge(String label, int count, Color color) {
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: color.withValues(alpha: 0.1),
          child: Text(
            '$count',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: color,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
