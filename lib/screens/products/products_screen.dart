import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../models/product.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';
import 'product_form_sheet.dart';

class ProductsScreen extends StatefulWidget {
  final bool selectionMode;

  const ProductsScreen({super.key, this.selectionMode = false});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> _filter(List<Product> list) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.hsnSac.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final sym = data.settings.currencySymbol;
    final filtered = _filter(data.products);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectionMode ? 'Pick Product' : 'Products & Services'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_product_fab',
        onPressed: () async {
          final created = await showProductFormSheet(context);
          if (created != null && widget.selectionMode && context.mounted) {
            Navigator.pop(context, created);
          }
        },
        icon: const Icon(Icons.add_box_outlined),
        label: const Text('Add Product'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search by product name, description, HSN/SAC...',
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
                    icon: Icons.inventory_2_outlined,
                    title: _query.isEmpty
                        ? 'No products saved yet'
                        : 'No matching products',
                    message: _query.isEmpty
                        ? 'Add frequently billed products or services with default HSN/SAC, unit, and rate.'
                        : 'Try adjusting your search query.',
                    actionLabel: _query.isEmpty ? 'Add Product' : null,
                    onAction: _query.isEmpty
                        ? () => showProductFormSheet(context)
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final product = filtered[idx];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          onTap: () {
                            if (widget.selectionMode) {
                              Navigator.pop(context, product);
                            } else {
                              showProductFormSheet(context, existing: product);
                            }
                          },
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppConstants.accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.inventory_2_outlined,
                              color: AppConstants.accentColor,
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (product.description.isNotEmpty)
                                  Text(
                                    product.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 10,
                                  children: [
                                    Text(
                                      'HSN: ${product.hsnSac.isNotEmpty ? product.hsnSac : '—'}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppConstants.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'Unit: ${product.unit}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppConstants.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'GST: ${product.defaultGstRate.toInt()}%',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppConstants.accentColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppFormatters.currency(
                                  product.defaultRate,
                                  symbol: sym,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppConstants.primaryColor,
                                ),
                              ),
                              if (!widget.selectionMode)
                                PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await showProductFormSheet(
                                        context,
                                        existing: product,
                                      );
                                    } else if (value == 'delete') {
                                      final ok = await showConfirmDialog(
                                        context,
                                        title: 'Delete Product?',
                                        message:
                                            'Delete "${product.name}" from your catalog?',
                                      );
                                      if (ok && context.mounted) {
                                        await data.deleteProduct(product.id);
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
