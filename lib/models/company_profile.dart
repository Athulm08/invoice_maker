import 'dart:convert';
import 'dart:typed_data';
import '../apps/constants.dart';

class CompanyProfile {
  final String name;
  final String tagline;
  final String address;
  final String district;
  final String state;
  final String pinCode;
  final String email;
  final String phone;
  final String gstin;
  final String stateCode;
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String branch;
  final String ifsc;
  final String authorizedSignatory;
  final String declaration;
  final String? logoBase64;
  final String? signatureBase64;
  final String? sealBase64;

  const CompanyProfile({
    this.name = '',
    this.tagline = '',
    this.address = '',
    this.district = '',
    this.state = '',
    this.pinCode = '',
    this.email = '',
    this.phone = '',
    this.gstin = '',
    this.stateCode = '',
    this.bankName = '',
    this.accountHolderName = '',
    this.accountNumber = '',
    this.branch = '',
    this.ifsc = '',
    this.authorizedSignatory = '',
    this.declaration = AppConstants.defaultDeclaration,
    this.logoBase64,
    this.signatureBase64,
    this.sealBase64,
  });

  bool get isEmpty => name.trim().isEmpty;

  Uint8List? get logoBytes => _decode(logoBase64);
  Uint8List? get signatureBytes => _decode(signatureBase64);
  Uint8List? get sealBytes => _decode(sealBase64);

  static Uint8List? _decode(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try {
      return base64Decode(b64);
    } catch (_) {
      return null;
    }
  }

  String get fullAddress {
    final parts = [
      address.trim(),
      district.trim(),
      if (state.trim().isNotEmpty && pinCode.trim().isNotEmpty)
        '${state.trim()} - ${pinCode.trim()}'
      else ...[
        state.trim(),
        pinCode.trim(),
      ],
    ].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }

  String get stateWithCode {
    if (state.trim().isEmpty && stateCode.trim().isEmpty) return '';
    if (stateCode.trim().isEmpty) return state.trim();
    if (state.trim().isEmpty) return 'Code: ${stateCode.trim()}';
    return '${state.trim()} (Code: ${stateCode.trim()})';
  }

  CompanyProfile copyWith({
    String? name,
    String? tagline,
    String? address,
    String? district,
    String? state,
    String? pinCode,
    String? email,
    String? phone,
    String? gstin,
    String? stateCode,
    String? bankName,
    String? accountHolderName,
    String? accountNumber,
    String? branch,
    String? ifsc,
    String? authorizedSignatory,
    String? declaration,
    String? logoBase64,
    bool clearLogo = false,
    String? signatureBase64,
    bool clearSignature = false,
    String? sealBase64,
    bool clearSeal = false,
  }) {
    return CompanyProfile(
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      address: address ?? this.address,
      district: district ?? this.district,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gstin: gstin ?? this.gstin,
      stateCode: stateCode ?? this.stateCode,
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      branch: branch ?? this.branch,
      ifsc: ifsc ?? this.ifsc,
      authorizedSignatory: authorizedSignatory ?? this.authorizedSignatory,
      declaration: declaration ?? this.declaration,
      logoBase64: clearLogo ? null : (logoBase64 ?? this.logoBase64),
      signatureBase64:
          clearSignature ? null : (signatureBase64 ?? this.signatureBase64),
      sealBase64: clearSeal ? null : (sealBase64 ?? this.sealBase64),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'tagline': tagline,
        'address': address,
        'district': district,
        'state': state,
        'pinCode': pinCode,
        'email': email,
        'phone': phone,
        'gstin': gstin,
        'stateCode': stateCode,
        'bankName': bankName,
        'accountHolderName': accountHolderName,
        'accountNumber': accountNumber,
        'branch': branch,
        'ifsc': ifsc,
        'authorizedSignatory': authorizedSignatory,
        'declaration': declaration,
        'logoBase64': logoBase64,
        'signatureBase64': signatureBase64,
        'sealBase64': sealBase64,
      };

  factory CompanyProfile.fromMap(Map<String, dynamic> map) => CompanyProfile(
        name: map['name'] as String? ?? '',
        tagline: map['tagline'] as String? ?? '',
        address: map['address'] as String? ?? '',
        district: map['district'] as String? ?? '',
        state: map['state'] as String? ?? '',
        pinCode: map['pinCode'] as String? ?? '',
        email: map['email'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        gstin: map['gstin'] as String? ?? '',
        stateCode: map['stateCode'] as String? ?? '',
        bankName: map['bankName'] as String? ?? '',
        accountHolderName: map['accountHolderName'] as String? ?? '',
        accountNumber: map['accountNumber'] as String? ?? '',
        branch: map['branch'] as String? ?? '',
        ifsc: map['ifsc'] as String? ?? '',
        authorizedSignatory: map['authorizedSignatory'] as String? ?? '',
        declaration:
            map['declaration'] as String? ?? AppConstants.defaultDeclaration,
        logoBase64: map['logoBase64'] as String?,
        signatureBase64: map['signatureBase64'] as String?,
        sealBase64: map['sealBase64'] as String?,
      );

  String toJson() => jsonEncode(toMap());

  factory CompanyProfile.fromJson(String source) =>
      CompanyProfile.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
