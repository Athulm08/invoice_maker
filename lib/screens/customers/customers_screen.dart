import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../models/customer.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/common_widgets.dart';
import 'customer_form_sheet.dart';

class CustomersScreen extends StatefulWidget {
  final bool selectionMode;

  const CustomersScreen({super.key, this.selectionMode = false});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Customer> _filter(List<Customer> list) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q) ||
          c.gstin.toLowerCase().contains(q) ||
          c.district.toLowerCase().contains(q) ||
          c.state.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final filtered = _filter(data.customers);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectionMode ? 'Select Customer' : 'Customers'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_customer_fab',
        onPressed: () async {
          final created = await showCustomerFormSheet(context);
          if (created != null && widget.selectionMode && context.mounted) {
            Navigator.pop(context, created);
          }
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Customer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by name, phone, GSTIN, city...',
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
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.people_outline,
                    title: _query.isEmpty
                        ? 'No customers yet'
                        : 'No matching customers',
                    message: _query.isEmpty
                        ? 'Save buyer details once and reuse them quickly when creating invoices and estimates.'
                        : 'Try adjusting your search query.',
                    actionLabel: _query.isEmpty ? 'Add Customer' : null,
                    onAction: _query.isEmpty
                        ? () => showCustomerFormSheet(context)
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final customer = filtered[idx];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          onTap: () {
                            if (widget.selectionMode) {
                              Navigator.pop(context, customer);
                            } else {
                              showCustomerFormSheet(context, existing: customer);
                            }
                          },
                          leading: CircleAvatar(
                            backgroundColor:
                                AppConstants.primaryColor.withValues(alpha: 0.1),
                            foregroundColor: AppConstants.primaryColor,
                            child: Text(
                              customer.name.isNotEmpty
                                  ? customer.name[0].toUpperCase()
                                  : 'C',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          title: Text(
                            customer.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (customer.fullAddress.isNotEmpty)
                                  Text(
                                    customer.fullAddress,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                const SizedBox(height: 2),
                                Wrap(
                                  spacing: 10,
                                  children: [
                                    if (customer.phone.isNotEmpty)
                                      Text(
                                        customer.phone,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppConstants.textSecondary,
                                        ),
                                      ),
                                    if (customer.gstin.isNotEmpty)
                                      Text(
                                        'GSTIN: ${customer.gstin}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppConstants.accentColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          trailing: widget.selectionMode
                              ? const Icon(Icons.chevron_right)
                              : PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await showCustomerFormSheet(
                                        context,
                                        existing: customer,
                                      );
                                    } else if (value == 'delete') {
                                      final ok = await showConfirmDialog(
                                        context,
                                        title: 'Delete Customer?',
                                        message:
                                            'Remove "${customer.name}" from saved customers? Existing invoices keep their snapshot.',
                                      );
                                      if (ok && context.mounted) {
                                        await data.deleteCustomer(customer.id);
                                      }
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit_outlined, size: 18),
                                          SizedBox(width: 8),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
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
                                            style: TextStyle(
                                              color: AppConstants.errorColor,
                                            ),
                                          ),
                                        ],
                                      ),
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
}
