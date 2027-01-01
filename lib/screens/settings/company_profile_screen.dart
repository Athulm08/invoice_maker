import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/branding_image.dart';
import '../../widgets/common_widgets.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _stateCodeCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _accountHolderCtrl;
  late final TextEditingController _accountNumberCtrl;
  late final TextEditingController _branchCtrl;
  late final TextEditingController _ifscCtrl;
  late final TextEditingController _signatoryCtrl;
  late final TextEditingController _declarationCtrl;

  String? _logoBase64;
  String? _signatureBase64;
  String? _sealBase64;

  @override
  void initState() {
    super.initState();
    final c = context.read<AppDataProvider>().companyProfile;
    _nameCtrl = TextEditingController(text: c.name);
    _taglineCtrl = TextEditingController(text: c.tagline);
    _addressCtrl = TextEditingController(text: c.address);
    _districtCtrl = TextEditingController(text: c.district);
    _stateCtrl = TextEditingController(text: c.state);
    _pinCtrl = TextEditingController(text: c.pinCode);
    _emailCtrl = TextEditingController(text: c.email);
    _phoneCtrl = TextEditingController(text: c.phone);
    _gstinCtrl = TextEditingController(text: c.gstin);
    _stateCodeCtrl = TextEditingController(text: c.stateCode);
    _bankNameCtrl = TextEditingController(text: c.bankName);
    _accountHolderCtrl = TextEditingController(text: c.accountHolderName);
    _accountNumberCtrl = TextEditingController(text: c.accountNumber);
    _branchCtrl = TextEditingController(text: c.branch);
    _ifscCtrl = TextEditingController(text: c.ifsc);
    _signatoryCtrl = TextEditingController(text: c.authorizedSignatory);
    _declarationCtrl = TextEditingController(text: c.declaration);
    _logoBase64 = c.logoBase64;
    _signatureBase64 = c.signatureBase64;
    _sealBase64 = c.sealBase64;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _addressCtrl.dispose();
    _districtCtrl.dispose();
    _stateCtrl.dispose();
    _pinCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _gstinCtrl.dispose();
    _stateCodeCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountHolderCtrl.dispose();
    _accountNumberCtrl.dispose();
    _branchCtrl.dispose();
    _ifscCtrl.dispose();
    _signatoryCtrl.dispose();
    _declarationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(String slot) async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);
      setState(() {
        if (slot == 'logo') _logoBase64 = encoded;
        if (slot == 'signature') _signatureBase64 = encoded;
        if (slot == 'seal') _sealBase64 = encoded;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick image: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppDataProvider>();
    final updated = provider.companyProfile.copyWith(
      name: _nameCtrl.text.trim(),
      tagline: _taglineCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pinCode: _pinCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gstin: _gstinCtrl.text.trim().toUpperCase(),
      stateCode: _stateCodeCtrl.text.trim(),
      bankName: _bankNameCtrl.text.trim(),
      accountHolderName: _accountHolderCtrl.text.trim(),
      accountNumber: _accountNumberCtrl.text.trim(),
      branch: _branchCtrl.text.trim(),
      ifsc: _ifscCtrl.text.trim().toUpperCase(),
      authorizedSignatory: _signatoryCtrl.text.trim(),
      declaration: _declarationCtrl.text.trim(),
      logoBase64: _logoBase64,
      clearLogo: _logoBase64 == null,
      signatureBase64: _signatureBase64,
      clearSignature: _signatureBase64 == null,
      sealBase64: _sealBase64,
      clearSeal: _sealBase64 == null,
    );
    await provider.updateCompanyProfile(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Company profile & branding saved!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Profile & Branding'),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionCard(
              title: 'Dynamic Branding Assets',
              subtitle:
                  'Tap any box to upload your Logo, Authorized Signature, or Seal. They appear automatically in previews and A4 PDFs.',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _brandingSlot(
                    label: 'Company Logo',
                    icon: Icons.business_outlined,
                    data: _logoBase64,
                    onPick: () => _pickImage('logo'),
                    onClear: () => setState(() => _logoBase64 = null),
                  ),
                  _brandingSlot(
                    label: 'Signature',
                    icon: Icons.draw_outlined,
                    data: _signatureBase64,
                    onPick: () => _pickImage('signature'),
                    onClear: () => setState(() => _signatureBase64 = null),
                  ),
                  _brandingSlot(
                    label: 'Company Seal',
                    icon: Icons.verified_outlined,
                    data: _sealBase64,
                    onPick: () => _pickImage('seal'),
                    onClear: () => setState(() => _sealBase64 = null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Business Information',
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Company Name *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _taglineCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tagline / Business Category',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(labelText: 'Street Address'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _districtCtrl,
                          decoration: const InputDecoration(labelText: 'District'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _pinCtrl,
                          decoration: const InputDecoration(labelText: 'PIN Code'),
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
                                  .any((s) => s.name == _stateCtrl.text)
                              ? _stateCtrl.text
                              : null,
                          decoration: const InputDecoration(labelText: 'State'),
                          isExpanded: true,
                          items: AppConstants.indianStates
                              .map((s) => DropdownMenuItem(
                                    value: s.name,
                                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _stateCtrl.text = val;
                                _stateCodeCtrl.text =
                                    AppConstants.stateCodeForName(val) ?? '';
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _stateCodeCtrl,
                          decoration: const InputDecoration(labelText: 'State Code'),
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
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(labelText: 'Phone'),
                          keyboardType: TextInputType.phone,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _emailCtrl,
                          decoration: const InputDecoration(labelText: 'Email'),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _gstinCtrl,
                    decoration: const InputDecoration(labelText: 'GSTIN / UIN'),
                    textCapitalization: TextCapitalization.characters,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Bank Details',
              child: Column(
                children: [
                  TextFormField(
                    controller: _bankNameCtrl,
                    decoration: const InputDecoration(labelText: 'Bank Name'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _accountHolderCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Account Holder Name'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _accountNumberCtrl,
                    decoration: const InputDecoration(labelText: 'Account Number'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _branchCtrl,
                          decoration: const InputDecoration(labelText: 'Branch'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _ifscCtrl,
                          decoration: const InputDecoration(labelText: 'IFSC Code'),
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Signatory & Declaration',
              child: Column(
                children: [
                  TextFormField(
                    controller: _signatoryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Authorized Signatory Name / Title',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _declarationCtrl,
                    decoration: const InputDecoration(labelText: 'Declaration Text'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Save Company Profile'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _brandingSlot({
    required String label,
    required IconData icon,
    required String? data,
    required VoidCallback onPick,
    required VoidCallback onClear,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            BrandingImageBox(
              base64Data: data,
              placeholderLabel: label,
              placeholderIcon: icon,
              width: double.infinity,
              height: 82,
              onTap: onPick,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: onPick,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  child: Text(
                    data == null ? 'Upload' : 'Replace',
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
                if (data != null)
                  IconButton(
                    onPressed: onClear,
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    tooltip: 'Remove',
                    icon: const Icon(
                      Icons.close,
                      color: AppConstants.errorColor,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
