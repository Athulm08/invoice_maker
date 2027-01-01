import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../models/invoice_document.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';
import '../invoice/invoice_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int>? onSwitchTab;

  const DashboardScreen({super.key, this.onSwitchTab});

  void _openCreate(BuildContext context, DocumentType type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceFormScreen(initialType: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final auth = context.watch<AuthProvider>();
    final sym = data.settings.currencySymbol;
    final dateFmt = data.settings.dateFormat;
    final company = data.companyProfile;
    final recent = data.recentDocuments;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('INVOICE MAKER'),
            if (company.name.isNotEmpty)
              Text(
                company.name,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppConstants.textSecondary,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: auth.isLoggedIn ? 'User Profile' : 'Sign In',
            onPressed: () => Navigator.pushNamed(
              context,
              auth.isLoggedIn ? AppRoutes.profile : AppRoutes.login,
            ),
            icon: CircleAvatar(
              radius: 15,
              backgroundColor: AppConstants.primaryColor.withValues(alpha: 0.1),
              child: Icon(
                auth.isLoggedIn ? Icons.person : Icons.person_outline,
                size: 18,
                color: AppConstants.primaryColor,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Setup banner if company profile is empty
          if (company.isEmpty) ...[
            InkWell(
              onTap: () => Navigator.pushNamed(context, AppRoutes.companyProfile),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppConstants.primaryColor, Color(0xFF2563EB)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.storefront_outlined, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Set up your Company Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Add business name, GSTIN, bank details, logo & signature.',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, color: Colors.white, size: 15),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // KPI Summary Grid (matches spec)
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.55,
            children: [
              _kpiCard(
                label: 'Total Invoices',
                value: '${data.totalInvoicesCount}',
                icon: Icons.receipt_long_outlined,
                color: AppConstants.primaryColor,
              ),
              _kpiCard(
                label: 'Estimates & Quotes',
                value: '${data.totalEstimatesCount + data.totalQuotationsCount}',
                icon: Icons.request_quote_outlined,
                color: AppConstants.accentColor,
              ),
              _kpiCard(
                label: 'Total Sales',
                value: AppFormatters.compactCurrency(
                  data.totalSalesAmount,
                  symbol: sym,
                ),
                icon: Icons.trending_up_rounded,
                color: AppConstants.successColor,
              ),
              _kpiCard(
                label: 'Pending Amount',
                value: AppFormatters.compactCurrency(
                  data.totalPendingAmount,
                  symbol: sym,
                ),
                icon: Icons.hourglass_top_rounded,
                color: AppConstants.warningColor,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Primary Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openCreate(context, DocumentType.invoice),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create Invoice'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.accentColor,
                  ),
                  onPressed: () => _openCreate(context, DocumentType.estimate),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Create Estimate'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openCreate(context, DocumentType.quotation),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Create Quotation'),
            ),
          ),
          const SizedBox(height: 18),

          // Quick Navigation Modules
          const Text(
            'Quick Access',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppConstants.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.92,
            children: [
              _quickTile(
                icon: Icons.people_outline,
                label: 'Customers',
                color: AppConstants.primaryColor,
                onTap: () => Navigator.pushNamed(context, AppRoutes.customers),
              ),
              _quickTile(
                icon: Icons.inventory_2_outlined,
                label: 'Products',
                color: AppConstants.accentColor,
                onTap: () => Navigator.pushNamed(context, AppRoutes.products),
              ),
              _quickTile(
                icon: Icons.history,
                label: 'History',
                color: const Color(0xFF7C3AED),
                onTap: () {
                  if (onSwitchTab != null) {
                    onSwitchTab!(1);
                  } else {
                    Navigator.pushNamed(context, AppRoutes.history);
                  }
                },
              ),
              _quickTile(
                icon: Icons.bar_chart_rounded,
                label: 'Reports',
                color: const Color(0xFFEA580C),
                onTap: () {
                  if (onSwitchTab != null) {
                    onSwitchTab!(2);
                  } else {
                    Navigator.pushNamed(context, AppRoutes.reports);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Recent Documents
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Documents',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppConstants.textPrimary,
                ),
              ),
              if (recent.isNotEmpty)
                TextButton(
                  onPressed: () {
                    if (onSwitchTab != null) {
                      onSwitchTab!(1);
                    } else {
                      Navigator.pushNamed(context, AppRoutes.history);
                    }
                  },
                  child: const Text('View All'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            Card(
              child: EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: 'No documents created yet',
                message:
                    'Create your first Invoice, Estimate, or Quotation — or load sample data to explore every module.',
                actionLabel: 'Create Invoice',
                onAction: () => _openCreate(context, DocumentType.invoice),
                secondaryLabel: 'Load Demo Data',
                onSecondary: () async {
                  await data.loadSampleData();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sample customers, products & documents loaded!'),
                    ),
                  );
                },
              ),
            )
          else
            ...recent.map(
              (doc) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.preview,
                      arguments: doc.id,
                    ),
                    title: Row(
                      children: [
                        Text(
                          doc.documentNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                        const SizedBox(width: 8),
                        DocTypeChip(type: doc.type),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${doc.buyerName}  •  ${AppFormatters.date(doc.documentDate, dateFmt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5),
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AppFormatters.currency(doc.grandTotal, symbol: sym),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        StatusBadge(status: doc.status),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kpiCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textSecondary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppConstants.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppConstants.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
