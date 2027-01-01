import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../apps/constants.dart';
import '../../apps/routes.dart';
import '../../models/models.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/document_numbering.dart';
import '../../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _invPrefixCtrl;
  late TextEditingController _invStartCtrl;
  late TextEditingController _estPrefixCtrl;
  late TextEditingController _estStartCtrl;
  late TextEditingController _qtnPrefixCtrl;
  late TextEditingController _qtnStartCtrl;
  late TextEditingController _currencyCtrl;
  late TextEditingController _footerCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppDataProvider>().settings;
    _invPrefixCtrl = TextEditingController(text: s.invoicePrefix);
    _invStartCtrl = TextEditingController(text: s.invoiceStartingNumber.toString());
    _estPrefixCtrl = TextEditingController(text: s.estimatePrefix);
    _estStartCtrl = TextEditingController(text: s.estimateStartingNumber.toString());
    _qtnPrefixCtrl = TextEditingController(text: s.quotationPrefix);
    _qtnStartCtrl = TextEditingController(text: s.quotationStartingNumber.toString());
    _currencyCtrl = TextEditingController(text: s.currencySymbol);
    _footerCtrl = TextEditingController(text: s.footerText);
  }

  @override
  void dispose() {
    _invPrefixCtrl.dispose();
    _invStartCtrl.dispose();
    _estPrefixCtrl.dispose();
    _estStartCtrl.dispose();
    _qtnPrefixCtrl.dispose();
    _qtnStartCtrl.dispose();
    _currencyCtrl.dispose();
    _footerCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveTextSettings(AppDataProvider data) async {
    final s = data.settings;
    await data.updateSettings(
      s.copyWith(
        invoicePrefix: _invPrefixCtrl.text.trim(),
        invoiceStartingNumber:
            int.tryParse(_invStartCtrl.text.trim()) ?? s.invoiceStartingNumber,
        estimatePrefix: _estPrefixCtrl.text.trim(),
        estimateStartingNumber:
            int.tryParse(_estStartCtrl.text.trim()) ?? s.estimateStartingNumber,
        quotationPrefix: _qtnPrefixCtrl.text.trim(),
        quotationStartingNumber:
            int.tryParse(_qtnStartCtrl.text.trim()) ?? s.quotationStartingNumber,
        currencySymbol: _currencyCtrl.text.trim().isEmpty
            ? '₹'
            : _currencyCtrl.text.trim(),
        footerText: _footerCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final auth = context.watch<AuthProvider>();
    final s = data.settings;
    final company = data.companyProfile;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Company Profile shortcut
          Card(
            child: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppConstants.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.business, color: AppConstants.primaryColor),
              ),
              title: Text(
                company.name.isNotEmpty ? company.name : 'Set Up Company Profile',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Business info, bank details, logo, signature & seal'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(context, AppRoutes.companyProfile),
            ),
          ),
          const SizedBox(height: 10),
          // Account shortcut
          Card(
            child: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppConstants.accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.person_outline, color: AppConstants.accentColor),
              ),
              title: Text(
                auth.isLoggedIn ? auth.currentUser!.fullName : 'Sign In / Register',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                auth.isLoggedIn
                    ? '${auth.currentUser!.email} • Manage profile & password'
                    : 'Optional local user account & login lock',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(
                context,
                auth.isLoggedIn ? AppRoutes.profile : AppRoutes.login,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Document Numbering
          SectionCard(
            title: 'Document Numbering & Format',
            subtitle:
                'Next Invoice: ${DocumentNumbering.preview(_invPrefixCtrl.text, int.tryParse(_invStartCtrl.text) ?? 1, s.numberPadding)}',
            child: Column(
              children: [
                _prefixRow('Invoice', _invPrefixCtrl, _invStartCtrl),
                const SizedBox(height: 10),
                _prefixRow('Estimate', _estPrefixCtrl, _estStartCtrl),
                const SizedBox(height: 10),
                _prefixRow('Quotation', _qtnPrefixCtrl, _qtnStartCtrl),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _currencyCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Currency Symbol'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        initialValue: AppConstants.dateFormats.contains(s.dateFormat)
                            ? s.dateFormat
                            : 'dd/MM/yyyy',
                        decoration: const InputDecoration(labelText: 'Date Format'),
                        items: AppConstants.dateFormats
                            .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            data.updateSettings(s.copyWith(dateFormat: v));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tax Defaults
          SectionCard(
            title: 'Tax Defaults',
            child: Column(
              children: [
                DropdownButtonFormField<GstMode>(
                  initialValue: s.defaultGstMode,
                  decoration: const InputDecoration(labelText: 'Default GST Mode'),
                  items: GstMode.values
                      .map((m) => DropdownMenuItem(value: m, child: Text(m.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      data.updateSettings(s.copyWith(defaultGstMode: v));
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<double>(
                  initialValue:
                      AppConstants.commonGstRates.contains(s.defaultGstRate)
                          ? s.defaultGstRate
                          : 18,
                  decoration: const InputDecoration(labelText: 'Default GST Rate'),
                  items: AppConstants.commonGstRates
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text('${r.toInt()}%'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      data.updateSettings(s.copyWith(defaultGstRate: v));
                    }
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Apply Round-Off by default'),
                  value: s.defaultApplyRoundOff,
                  onChanged: (v) =>
                      data.updateSettings(s.copyWith(defaultApplyRoundOff: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // PDF Layout Settings
          SectionCard(
            title: 'PDF Template Options',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<LogoPosition>(
                        initialValue: s.logoPosition,
                        decoration:
                            const InputDecoration(labelText: 'Logo Position'),
                        items: LogoPosition.values
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.label),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            data.updateSettings(s.copyWith(logoPosition: v));
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: s.pageSize,
                        decoration: const InputDecoration(labelText: 'Page Size'),
                        items: const [
                          DropdownMenuItem(value: 'A4', child: Text('A4')),
                          DropdownMenuItem(value: 'Letter', child: Text('Letter')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            data.updateSettings(s.copyWith(pageSize: v));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _footerCtrl,
                  decoration: const InputDecoration(labelText: 'PDF Footer Text'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Authorized Signature'),
                  value: s.showSignature,
                  onChanged: (v) =>
                      data.updateSettings(s.copyWith(showSignature: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Company Seal'),
                  value: s.showSeal,
                  onChanged: (v) => data.updateSettings(s.copyWith(showSeal: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Bank Details'),
                  value: s.showBankDetails,
                  onChanged: (v) =>
                      data.updateSettings(s.copyWith(showBankDetails: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Material Specifications'),
                  value: s.showSpecifications,
                  onChanged: (v) =>
                      data.updateSettings(s.copyWith(showSpecifications: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Declaration'),
                  value: s.showDeclaration,
                  onChanged: (v) =>
                      data.updateSettings(s.copyWith(showDeclaration: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          ElevatedButton.icon(
            onPressed: () => _saveTextSettings(data),
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Save Prefix, Currency & Footer'),
          ),
          const SizedBox(height: 14),

          // Security & Data Management
          SectionCard(
            title: 'Security & Data',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Require Sign-In on Launch'),
                  subtitle: Text(
                    auth.hasAnyAccount
                        ? 'Prompt for login when opening the app'
                        : 'Create an account first to enable launch lock',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: s.requireAuthOnLaunch && auth.hasAnyAccount,
                  onChanged: auth.hasAnyAccount
                      ? (v) => data
                          .updateSettings(s.copyWith(requireAuthOnLaunch: v))
                      : null,
                ),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await data.loadSampleData();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sample business data loaded!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.dataset_outlined, size: 18),
                        label: const Text('Load Demo Data'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstants.errorColor,
                        ),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: 'Clear All Data?',
                            message:
                                'Delete saved company profile, customers, products, and all documents?',
                            confirmLabel: 'Clear All',
                          );
                          if (ok && context.mounted) {
                            await data.clearAllBusinessData();
                          }
                        },
                        icon: const Icon(Icons.delete_forever_outlined, size: 18),
                        label: const Text('Clear Data'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _prefixRow(
    String label,
    TextEditingController prefixCtrl,
    TextEditingController startCtrl,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            controller: prefixCtrl,
            decoration: InputDecoration(labelText: '$label Prefix'),
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: startCtrl,
            decoration: const InputDecoration(labelText: 'Start #'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}
