import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../models/product.dart';
import '../../providers/app_data_provider.dart';

Future<Product?> showProductFormSheet(
  BuildContext context, {
  Product? existing,
}) {
  return showModalBottomSheet<Product>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _ProductFormSheet(existing: existing),
  );
}

class _ProductFormSheet extends StatefulWidget {
  final Product? existing;

  const _ProductFormSheet({this.existing});

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _hsnCtrl;
  late final TextEditingController _rateCtrl;
  late String _unit;
  late double _gstRate;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _hsnCtrl = TextEditingController(text: p?.hsnSac ?? '');
    _rateCtrl = TextEditingController(
      text: p != null && p.defaultRate > 0 ? p.defaultRate.toString() : '',
    );
    _unit = p != null && AppConstants.units.contains(p.unit) ? p.unit : 'NOS';
    _gstRate = p?.defaultGstRate ?? 18;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _hsnCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppDataProvider>();
    final product = Product(
      id: widget.existing?.id ?? provider.newId(),
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      hsnSac: _hsnCtrl.text.trim(),
      unit: _unit,
      defaultRate: double.tryParse(_rateCtrl.text.trim()) ?? 0,
      defaultGstRate: _gstRate,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    await provider.saveProduct(product);
    if (mounted) Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final currency = context.read<AppDataProvider>().settings.currencySymbol;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null ? 'Add Product / Service' : 'Edit Product',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Product Name *',
                  hintText: 'e.g. Steel Window 100×135',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional material / specification summary',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _hsnCtrl,
                      decoration: const InputDecoration(labelText: 'HSN / SAC Code'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: AppConstants.units
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _unit = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rateCtrl,
                      decoration: InputDecoration(
                        labelText: 'Default Rate ($currency) *',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Enter valid rate';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<double>(
                      initialValue: AppConstants.commonGstRates.contains(_gstRate)
                          ? _gstRate
                          : 18,
                      decoration: const InputDecoration(labelText: 'Default GST %'),
                      items: AppConstants.commonGstRates
                          .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text('${r.toInt()}%'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _gstRate = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(
                  widget.existing == null ? 'Save Product' : 'Update Product',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
