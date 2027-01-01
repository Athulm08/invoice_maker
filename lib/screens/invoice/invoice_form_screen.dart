import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../models/models.dart';
import '../../providers/app_data_provider.dart';
import '../../services/amount_in_words.dart';
import '../../services/invoice_calculator.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/formatters.dart';
import '../customers/customers_screen.dart';
import '../products/products_screen.dart';

class InvoiceFormScreen extends StatefulWidget {
  final DocumentType initialType;
  final InvoiceDocument? existing;

  const InvoiceFormScreen({
    super.key,
    this.initialType = DocumentType.invoice,
    this.existing,
  });

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late DocumentType _type;
  late DocumentStatus _status;
  late DateTime _documentDate;
  DateTime? _poDate;
  String? _customerId;

  late TextEditingController _docNumberCtrl;
  late TextEditingController _poNumberCtrl;
  late TextEditingController _destinationCtrl;
  late TextEditingController _contactCtrl;

  late TextEditingController _buyerNameCtrl;
  late TextEditingController _buyerAddressCtrl;
  late TextEditingController _buyerDistrictCtrl;
  late TextEditingController _buyerStateCtrl;
  late TextEditingController _buyerPinCtrl;
  late TextEditingController _buyerPhoneCtrl;
  late TextEditingController _buyerEmailCtrl;
  late TextEditingController _buyerGstinCtrl;
  late TextEditingController _buyerStateCodeCtrl;

  late TextEditingController _discountCtrl;
  late TextEditingController _gstRateCtrl;
  late TextEditingController _amountPaidCtrl;
  late TextEditingController _notesCtrl;

  late DiscountType _discountType;
  late GstMode _gstMode;
  late bool _applyRoundOff;

  late List<InvoiceItem> _items;
  late List<MaterialSpec> _specs;
  bool _numberManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    final data = context.read<AppDataProvider>();
    final e = widget.existing;
    final s = data.settings;

    _type = e?.type ?? widget.initialType;
    _status = e?.status ??
        (_type == DocumentType.invoice
            ? DocumentStatus.pending
            : DocumentStatus.draft);
    _documentDate = e?.documentDate ?? DateTime.now();
    _poDate = e?.poDate;
    _customerId = e?.customerId;

    _docNumberCtrl = TextEditingController(
      text: e?.documentNumber ?? data.generateNextDocumentNumber(_type),
    );
    _poNumberCtrl = TextEditingController(text: e?.poNumber ?? '');
    _destinationCtrl = TextEditingController(text: e?.destination ?? '');
    _contactCtrl = TextEditingController(text: e?.contactNumber ?? '');

    _buyerNameCtrl = TextEditingController(text: e?.buyerName ?? '');
    _buyerAddressCtrl = TextEditingController(text: e?.buyerAddress ?? '');
    _buyerDistrictCtrl = TextEditingController(text: e?.buyerDistrict ?? '');
    _buyerStateCtrl = TextEditingController(text: e?.buyerState ?? '');
    _buyerPinCtrl = TextEditingController(text: e?.buyerPinCode ?? '');
    _buyerPhoneCtrl = TextEditingController(text: e?.buyerPhone ?? '');
    _buyerEmailCtrl = TextEditingController(text: e?.buyerEmail ?? '');
    _buyerGstinCtrl = TextEditingController(text: e?.buyerGstin ?? '');
    _buyerStateCodeCtrl = TextEditingController(text: e?.buyerStateCode ?? '');

    _discountType = e?.discountType ?? DiscountType.amount;
    _discountCtrl = TextEditingController(
      text: e != null && e.discountValue > 0
          ? AppFormatters.number(e.discountValue)
          : '',
    );
    _gstMode = e?.gstMode ?? s.defaultGstMode;
    _gstRateCtrl = TextEditingController(
      text: AppFormatters.number(e?.gstRate ?? s.defaultGstRate),
    );
    _applyRoundOff = e?.applyRoundOff ?? s.defaultApplyRoundOff;
    _amountPaidCtrl = TextEditingController(
      text: e != null && e.amountPaid > 0
          ? AppFormatters.number(e.amountPaid)
          : '',
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');

    _items = e != null ? List<InvoiceItem>.from(e.items) : [];
    _specs =
        e != null ? List<MaterialSpec>.from(e.specifications) : [];
  }

  @override
  void dispose() {
    _docNumberCtrl.dispose();
    _poNumberCtrl.dispose();
    _destinationCtrl.dispose();
    _contactCtrl.dispose();
    _buyerNameCtrl.dispose();
    _buyerAddressCtrl.dispose();
    _buyerDistrictCtrl.dispose();
    _buyerStateCtrl.dispose();
    _buyerPinCtrl.dispose();
    _buyerPhoneCtrl.dispose();
    _buyerEmailCtrl.dispose();
    _buyerGstinCtrl.dispose();
    _buyerStateCodeCtrl.dispose();
    _discountCtrl.dispose();
    _gstRateCtrl.dispose();
    _amountPaidCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  CalculationSummary get _summary => InvoiceCalculator.calculate(
        items: _items,
        discountType: _discountType,
        discountValue: double.tryParse(_discountCtrl.text.trim()) ?? 0,
        gstMode: _gstMode,
        gstRate: double.tryParse(_gstRateCtrl.text.trim()) ?? 0,
        applyRoundOff: _applyRoundOff,
      );

  Future<void> _pickDate({required bool isPoDate}) async {
    final initial = isPoDate ? (_poDate ?? DateTime.now()) : _documentDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isPoDate) {
        _poDate = picked;
      } else {
        _documentDate = picked;
      }
    });
  }

  Future<void> _pickCustomer() async {
    final selected = await Navigator.push<Customer>(
      context,
      MaterialPageRoute(
        builder: (_) => const CustomersScreen(selectionMode: true),
      ),
    );
    if (selected == null || !mounted) return;
    final companyCode =
        context.read<AppDataProvider>().companyProfile.stateCode;
    final suggestedGst = InvoiceCalculator.suggestGstMode(
      companyStateCode: companyCode,
      buyerStateCode: selected.stateCode,
      fallback: _gstMode,
    );
    setState(() {
      _customerId = selected.id;
      _buyerNameCtrl.text = selected.name;
      _buyerAddressCtrl.text = selected.address;
      _buyerDistrictCtrl.text = selected.district;
      _buyerStateCtrl.text = selected.state;
      _buyerPinCtrl.text = selected.pinCode;
      _buyerPhoneCtrl.text = selected.phone;
      _buyerEmailCtrl.text = selected.email;
      _buyerGstinCtrl.text = selected.gstin;
      _buyerStateCodeCtrl.text = selected.stateCode;
      if (_contactCtrl.text.trim().isEmpty) {
        _contactCtrl.text = selected.phone;
      }
      if (_destinationCtrl.text.trim().isEmpty && selected.district.isNotEmpty) {
        _destinationCtrl.text = selected.district;
      }
      if (_gstMode != GstMode.none) {
        _gstMode = suggestedGst;
      }
    });
  }

  Future<void> _addItemFromCatalog() async {
    final product = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) => const ProductsScreen(selectionMode: true),
      ),
    );
    if (product == null || !mounted) return;
    final data = context.read<AppDataProvider>();
    final newItem = InvoiceItem(
      id: data.newId(),
      productId: product.id,
      name: product.name,
      description: product.description,
      hsnSac: product.hsnSac,
      quantity: 1,
      unit: product.unit,
      rate: product.defaultRate,
    );
    final edited = await _showItemDialog(item: newItem, isNew: true);
    if (edited != null) {
      setState(() => _items.add(edited));
    }
  }

  Future<void> _addCustomItem() async {
    final data = context.read<AppDataProvider>();
    final newItem = InvoiceItem(
      id: data.newId(),
      name: '',
      unit: 'NOS',
      quantity: 1,
      rate: 0,
    );
    final edited = await _showItemDialog(item: newItem, isNew: true);
    if (edited != null) {
      setState(() => _items.add(edited));
    }
  }

  Future<InvoiceItem?> _showItemDialog({
    required InvoiceItem item,
    required bool isNew,
  }) {
    final nameCtrl = TextEditingController(text: item.name);
    final descCtrl = TextEditingController(text: item.description);
    final hsnCtrl = TextEditingController(text: item.hsnSac);
    final qtyCtrl = TextEditingController(text: AppFormatters.number(item.quantity));
    final rateCtrl = TextEditingController(
      text: item.rate > 0 ? item.rate.toString() : '',
    );
    String unit = AppConstants.units.contains(item.unit) ? item.unit : 'NOS';
    final key = GlobalKey<FormState>();

    return showModalBottomSheet<InvoiceItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0;
          final rate = double.tryParse(rateCtrl.text.trim()) ?? 0;
          final amount = qty * rate;
          final sym = context.read<AppDataProvider>().settings.currencySymbol;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: key,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            isNew ? 'Add Line Item' : 'Edit Line Item',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Item Name *',
                        hintText: 'e.g. Steel Window 100×135',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Description / Size Details',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: hsnCtrl,
                            decoration:
                                const InputDecoration(labelText: 'HSN / SAC'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: unit,
                            decoration: const InputDecoration(labelText: 'Unit'),
                            items: AppConstants.units
                                .map((u) =>
                                    DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => unit = v);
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
                            controller: qtyCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Quantity *'),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setSheetState(() {}),
                            validator: (v) {
                              final p = double.tryParse(v?.trim() ?? '');
                              return (p == null || p <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: rateCtrl,
                            decoration:
                                InputDecoration(labelText: 'Rate ($sym) *'),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => setSheetState(() {}),
                            validator: (v) {
                              final p = double.tryParse(v?.trim() ?? '');
                              return (p == null || p < 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Line Total (Qty × Rate)',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                          Text(
                            AppFormatters.currency(amount, symbol: sym),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (!key.currentState!.validate()) return;
                        Navigator.pop(
                          ctx,
                          item.copyWith(
                            name: nameCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            hsnSac: hsnCtrl.text.trim(),
                            quantity: double.tryParse(qtyCtrl.text.trim()) ?? 1,
                            unit: unit,
                            rate: double.tryParse(rateCtrl.text.trim()) ?? 0,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(isNew ? 'Add Item' : 'Update Item'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _addOrEditSpec({MaterialSpec? existing, int? index}) async {
    final specCtrl =
        TextEditingController(text: existing?.specification ?? '');
    final detailsCtrl = TextEditingController(text: existing?.details ?? '');
    final data = context.read<AppDataProvider>();

    final result = await showDialog<MaterialSpec>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? 'Add Specification' : 'Edit Specification',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: specCtrl,
              decoration: const InputDecoration(
                labelText: 'Specification Title',
                hintText: 'e.g. Window Frame, Payment Terms',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: detailsCtrl,
              decoration: const InputDecoration(
                labelText: 'Details',
                hintText: 'e.g. TATA GALVANO / 50% Advance',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (specCtrl.text.trim().isEmpty) return;
              Navigator.pop(
                ctx,
                MaterialSpec(
                  id: existing?.id ?? data.newId(),
                  specification: specCtrl.text.trim(),
                  details: detailsCtrl.text.trim(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null) return;
    setState(() {
      if (index != null) {
        _specs[index] = result;
      } else {
        _specs.add(result);
      }
    });
  }

  void _insertDefaultSpecs() {
    final data = context.read<AppDataProvider>();
    setState(() {
      for (final entry in AppConstants.defaultSpecTemplates) {
        if (!_specs.any((s) =>
            s.specification.toLowerCase() == entry.key.toLowerCase())) {
          _specs.add(MaterialSpec(
            id: data.newId(),
            specification: entry.key,
            details: entry.value,
          ));
        }
      }
    });
  }

  Future<void> _save({required bool openPreview}) async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill the required fields.')),
      );
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one product or service item.')),
      );
      return;
    }

    final data = context.read<AppDataProvider>();
    final now = DateTime.now();
    final paidInput = double.tryParse(_amountPaidCtrl.text.trim()) ?? 0;
    final summary = _summary;
    final effectivePaid = _status == DocumentStatus.paid
        ? summary.grandTotal
        : paidInput;

    final doc = InvoiceDocument(
      id: widget.existing?.id ?? data.newId(),
      type: _type,
      status: _status,
      documentNumber: _docNumberCtrl.text.trim().isNotEmpty
          ? _docNumberCtrl.text.trim()
          : data.generateNextDocumentNumber(_type),
      documentDate: _documentDate,
      poNumber: _poNumberCtrl.text.trim(),
      poDate: _poDate,
      destination: _destinationCtrl.text.trim(),
      contactNumber: _contactCtrl.text.trim(),
      customerId: _customerId,
      buyerName: _buyerNameCtrl.text.trim(),
      buyerAddress: _buyerAddressCtrl.text.trim(),
      buyerDistrict: _buyerDistrictCtrl.text.trim(),
      buyerState: _buyerStateCtrl.text.trim(),
      buyerPinCode: _buyerPinCtrl.text.trim(),
      buyerPhone: _buyerPhoneCtrl.text.trim(),
      buyerEmail: _buyerEmailCtrl.text.trim(),
      buyerGstin: _buyerGstinCtrl.text.trim().toUpperCase(),
      buyerStateCode: _buyerStateCodeCtrl.text.trim(),
      items: _items,
      specifications: _specs,
      discountType: _discountType,
      discountValue: double.tryParse(_discountCtrl.text.trim()) ?? 0,
      gstMode: _gstMode,
      gstRate: double.tryParse(_gstRateCtrl.text.trim()) ?? 0,
      applyRoundOff: _applyRoundOff,
      amountPaid: effectivePaid,
      notes: _notesCtrl.text.trim(),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    final saved = await data.saveInvoice(doc);
    if (!mounted) return;

    if (openPreview) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.preview,
        arguments: saved.id,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${saved.type.label} ${saved.documentNumber} saved!')),
      );
      Navigator.pop(context, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final sym = data.settings.currencySymbol;
    final dateFmt = data.settings.dateFormat;
    final summary = _summary;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null
              ? 'Create ${_type.label}'
              : 'Edit ${_type.label}',
        ),
        actions: [
          TextButton(
            onPressed: () => _save(openPreview: false),
            child: const Text('Save'),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'GRAND TOTAL',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppConstants.textSecondary,
                      ),
                    ),
                    Text(
                      AppFormatters.currency(summary.grandTotal, symbol: sym),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton(
                onPressed: () => _save(openPreview: false),
                child: const Text('Save'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _save(openPreview: true),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('Preview PDF'),
              ),
            ],
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Document type switcher
            SegmentedButton<DocumentType>(
              segments: DocumentType.values
                  .map((t) => ButtonSegment(value: t, label: Text(t.label)))
                  .toList(),
              selected: {_type},
              onSelectionChanged: (selected) {
                final nextType = selected.first;
                setState(() {
                  _type = nextType;
                  if (widget.existing == null && !_numberManuallyEdited) {
                    _docNumberCtrl.text =
                        data.generateNextDocumentNumber(nextType);
                  }
                });
              },
            ),
            const SizedBox(height: 14),

            // Document details
            SectionCard(
              title: 'Document Details',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _docNumberCtrl,
                          decoration: InputDecoration(
                            labelText: '${_type.numberLabel} *',
                          ),
                          onChanged: (_) => _numberManuallyEdited = true,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Required'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<DocumentStatus>(
                          initialValue: _status,
                          decoration: const InputDecoration(labelText: 'Status'),
                          items: DocumentStatus.values
                              .map((st) => DropdownMenuItem(
                                    value: st,
                                    child: Text(st.label),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _status = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(isPoDate: false),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Document Date',
                              suffixIcon: Icon(Icons.calendar_today, size: 16),
                            ),
                            child: Text(AppFormatters.date(_documentDate, dateFmt)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(isPoDate: true),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'PO Date',
                              suffixIcon: _poDate != null
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 16),
                                      onPressed: () =>
                                          setState(() => _poDate = null),
                                    )
                                  : const Icon(Icons.calendar_today, size: 16),
                            ),
                            child: Text(
                              _poDate != null
                                  ? AppFormatters.date(_poDate!, dateFmt)
                                  : 'Optional',
                              style: TextStyle(
                                color: _poDate != null
                                    ? AppConstants.textPrimary
                                    : AppConstants.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _poNumberCtrl,
                          decoration:
                              const InputDecoration(labelText: 'PO Number'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _destinationCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Destination'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Buyer details
            SectionCard(
              title: 'Buyer / Customer Details',
              trailing: TextButton.icon(
                onPressed: _pickCustomer,
                icon: const Icon(Icons.person_search_outlined, size: 18),
                label: const Text('Select Saved'),
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _buyerNameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Buyer Name *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _buyerAddressCtrl,
                    decoration: const InputDecoration(labelText: 'Address'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _buyerDistrictCtrl,
                          decoration:
                              const InputDecoration(labelText: 'District'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _buyerPinCtrl,
                          decoration:
                              const InputDecoration(labelText: 'PIN Code'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<String>(
                          initialValue: AppConstants.indianStates
                                  .any((st) => st.name == _buyerStateCtrl.text)
                              ? _buyerStateCtrl.text
                              : null,
                          decoration: const InputDecoration(labelText: 'State'),
                          isExpanded: true,
                          items: AppConstants.indianStates
                              .map((st) => DropdownMenuItem(
                                    value: st.name,
                                    child: Text(
                                      st.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              final code =
                                  AppConstants.stateCodeForName(val) ?? '';
                              setState(() {
                                _buyerStateCtrl.text = val;
                                _buyerStateCodeCtrl.text = code;
                                if (_gstMode != GstMode.none) {
                                  _gstMode = InvoiceCalculator.suggestGstMode(
                                    companyStateCode:
                                        data.companyProfile.stateCode,
                                    buyerStateCode: code,
                                    fallback: _gstMode,
                                  );
                                }
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _buyerStateCodeCtrl,
                          decoration:
                              const InputDecoration(labelText: 'State Code'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _contactCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Contact No.'),
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _buyerGstinCtrl,
                          decoration:
                              const InputDecoration(labelText: 'GSTIN / UIN'),
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Line items
            SectionCard(
              title: 'Products & Services (${_items.length})',
              subtitle: 'Amount = Quantity × Rate (auto-calculated)',
              trailing: Wrap(
                spacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: _addItemFromCatalog,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                    ),
                    icon: const Icon(Icons.inventory_2_outlined, size: 15),
                    label: const Text('Catalog', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addCustomItem,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                    ),
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Custom', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              child: _items.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppConstants.surfaceColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppConstants.borderColor),
                      ),
                      child: const Text(
                        'No items added yet. Pick from your catalog or add a custom item.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppConstants.textSecondary,
                        ),
                      ),
                    )
                  : Column(
                      children: _items.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: idx == _items.length - 1 ? 0 : 10,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppConstants.surfaceColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppConstants.borderColor),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: AppConstants.primaryColor
                                    .withValues(alpha: 0.1),
                                child: Text(
                                  '${idx + 1}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppConstants.primaryColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: InkWell(
                                  onTap: () async {
                                    final edited = await _showItemDialog(
                                      item: item,
                                      isNew: false,
                                    );
                                    if (edited != null) {
                                      setState(() => _items[idx] = edited);
                                    }
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (item.description.isNotEmpty)
                                        Text(
                                          item.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppConstants.textSecondary,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${AppFormatters.number(item.quantity)} ${item.unit} × ${AppFormatters.currency(item.rate, symbol: sym)}'
                                        '${item.hsnSac.isNotEmpty ? ' • HSN ${item.hsnSac}' : ''}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppConstants.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.currency(item.amount,
                                        symbol: sym),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: AppConstants.primaryColor,
                                    ),
                                  ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 17,
                                        tooltip: 'Edit item',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () async {
                                          final edited = await _showItemDialog(
                                            item: item,
                                            isNew: false,
                                          );
                                          if (edited != null) {
                                            setState(() => _items[idx] = edited);
                                          }
                                        },
                                      ),
                                      IconButton(
                                        visualDensity: VisualDensity.compact,
                                        iconSize: 17,
                                        tooltip: 'Remove item',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: AppConstants.errorColor,
                                        ),
                                        onPressed: () =>
                                            setState(() => _items.removeAt(idx)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 14),

            // Tax, Discount & Summary
            SectionCard(
              title: 'Discount, GST & Totals',
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _discountCtrl,
                          decoration: InputDecoration(
                            labelText: _discountType == DiscountType.percentage
                                ? 'Discount (%)'
                                : 'Discount ($sym)',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: SegmentedButton<DiscountType>(
                          segments: const [
                            ButtonSegment(
                              value: DiscountType.amount,
                              label: Text('₹'),
                            ),
                            ButtonSegment(
                              value: DiscountType.percentage,
                              label: Text('%'),
                            ),
                          ],
                          selected: {_discountType},
                          onSelectionChanged: (s) =>
                              setState(() => _discountType = s.first),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: DropdownButtonFormField<GstMode>(
                          initialValue: _gstMode,
                          decoration:
                              const InputDecoration(labelText: 'Tax Mode'),
                          isExpanded: true,
                          items: GstMode.values
                              .map((m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(
                                      m.label,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _gstMode = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _gstRateCtrl,
                          enabled: _gstMode != GstMode.none,
                          decoration:
                              const InputDecoration(labelText: 'GST %'),
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: AppConstants.commonGstRates
                        .map((r) => ChoiceChip(
                              label: Text('${r.toInt()}%'),
                              selected: _gstMode != GstMode.none &&
                                  (double.tryParse(_gstRateCtrl.text) ?? -1) ==
                                      r,
                              onSelected: (_) {
                                setState(() {
                                  if (r == 0) {
                                    _gstMode = GstMode.none;
                                    _gstRateCtrl.text = '0';
                                  } else {
                                    if (_gstMode == GstMode.none) {
                                      _gstMode = GstMode.cgstSgst;
                                    }
                                    _gstRateCtrl.text = r.toInt().toString();
                                  }
                                });
                              },
                            ))
                        .toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Round Off Grand Total',
                      style: TextStyle(fontSize: 14),
                    ),
                    value: _applyRoundOff,
                    onChanged: (v) => setState(() => _applyRoundOff = v),
                  ),
                  if (_type == DocumentType.invoice &&
                      _status == DocumentStatus.partiallyPaid) ...[
                    TextField(
                      controller: _amountPaidCtrl,
                      decoration: InputDecoration(
                        labelText: 'Amount Received / Advance ($sym)',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const Divider(),
                  const SizedBox(height: 8),
                  _sumRow('Subtotal', summary.subtotal, sym),
                  if (summary.discountAmount > 0)
                    _sumRow('Discount', -summary.discountAmount, sym),
                  if (_gstMode == GstMode.cgstSgst && summary.totalTax > 0) ...[
                    _sumRow(
                      'CGST (${AppFormatters.number(summary.cgstRate)}%)',
                      summary.cgstAmount,
                      sym,
                    ),
                    _sumRow(
                      'SGST (${AppFormatters.number(summary.sgstRate)}%)',
                      summary.sgstAmount,
                      sym,
                    ),
                  ],
                  if (_gstMode == GstMode.igst && summary.totalTax > 0)
                    _sumRow(
                      'IGST (${AppFormatters.number(summary.igstRate)}%)',
                      summary.igstAmount,
                      sym,
                    ),
                  if (_applyRoundOff)
                    _sumRow('Round Off', summary.roundOff, sym),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Grand Total',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        AppFormatters.currency(summary.grandTotal, symbol: sym),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppConstants.surfaceColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AMOUNT IN WORDS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: AppConstants.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AmountInWords.convert(summary.grandTotal),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Material specifications & terms
            SectionCard(
              title: 'Material Specifications & Terms',
              subtitle: 'Displayed below totals on your invoice/estimate PDF',
              trailing: Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: _insertDefaultSpecs,
                    child: const Text('Templates', style: TextStyle(fontSize: 12)),
                  ),
                  TextButton.icon(
                    onPressed: () => _addOrEditSpec(),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              child: _specs.isEmpty
                  ? const Text(
                      'No specifications added. Tap "Templates" to load common material & payment terms or "Add" for a custom row.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondary,
                      ),
                    )
                  : Column(
                      children: _specs.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final spec = entry.value;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            spec.specification,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(spec.details),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () =>
                                    _addOrEditSpec(existing: spec, index: idx),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: AppConstants.errorColor,
                                ),
                                onPressed: () =>
                                    setState(() => _specs.removeAt(idx)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 14),

            // Additional Notes
            SectionCard(
              title: 'Additional Notes',
              child: TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  hintText: 'Delivery instructions, validity period, or remarks...',
                ),
                maxLines: 3,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sumRow(String label, double value, String sym) {
    final prefix = value < 0 ? '- ' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppConstants.textSecondary,
            ),
          ),
          Text(
            '$prefix${AppFormatters.currency(value.abs(), symbol: sym)}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
