import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../apps/constants.dart';
import '../models/models.dart';
import '../services/document_numbering.dart';
import '../services/invoice_calculator.dart';
import '../services/storage_service.dart';

class CustomerSalesSummary {
  final String customerName;
  final int documentCount;
  final double totalAmount;
  final double pendingAmount;

  const CustomerSalesSummary({
    required this.customerName,
    required this.documentCount,
    required this.totalAmount,
    required this.pendingAmount,
  });
}

class MonthlySalesPoint {
  final String label;
  final DateTime month;
  final double total;
  final int count;

  const MonthlySalesPoint({
    required this.label,
    required this.month,
    required this.total,
    required this.count,
  });
}

class AppDataProvider extends ChangeNotifier {
  final StorageService _storage;
  final Uuid _uuid = const Uuid();

  bool _isLoaded = false;
  CompanyProfile _companyProfile = const CompanyProfile();
  AppSettings _settings = const AppSettings();
  List<Customer> _customers = [];
  List<Product> _products = [];
  List<InvoiceDocument> _invoices = [];

  AppDataProvider(this._storage);

  bool get isLoaded => _isLoaded;
  CompanyProfile get companyProfile => _companyProfile;
  AppSettings get settings => _settings;
  List<Customer> get customers => List.unmodifiable(_customers);
  List<Product> get products => List.unmodifiable(_products);
  List<InvoiceDocument> get invoices => List.unmodifiable(_invoices);

  Future<void> initialize() async {
    final results = await Future.wait([
      _storage.loadCompanyProfile(),
      _storage.loadSettings(),
      _storage.loadCustomers(),
      _storage.loadProducts(),
      _storage.loadInvoices(),
    ]);
    _companyProfile = results[0] as CompanyProfile;
    _settings = results[1] as AppSettings;
    _customers = (results[2] as List<Customer>)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _products = (results[3] as List<Product>)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _invoices = (results[4] as List<InvoiceDocument>)
      ..sort((a, b) => b.documentDate.compareTo(a.documentDate));
    _isLoaded = true;
    notifyListeners();
  }

  String newId() => _uuid.v4();

  // ---------------------------------------------------------------------------
  // Dashboard & Report Aggregations
  // ---------------------------------------------------------------------------

  int get totalInvoicesCount =>
      _invoices.where((d) => d.type == DocumentType.invoice).length;

  int get totalEstimatesCount =>
      _invoices.where((d) => d.type == DocumentType.estimate).length;

  int get totalQuotationsCount =>
      _invoices.where((d) => d.type == DocumentType.quotation).length;

  double get totalSalesAmount => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.grandTotal);

  double get totalCollectedAmount => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(
        0,
        (sum, d) =>
            sum + (d.status == DocumentStatus.paid ? d.grandTotal : d.amountPaid),
      );

  double get totalPendingAmount => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled &&
          d.status != DocumentStatus.paid)
      .fold<double>(0, (sum, d) => sum + d.pendingAmount);

  double get totalEstimatedPipeline => _invoices
      .where((d) =>
          (d.type == DocumentType.estimate ||
              d.type == DocumentType.quotation) &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.grandTotal);

  double get totalCgst => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.cgstAmount);

  double get totalSgst => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.sgstAmount);

  double get totalIgst => _invoices
      .where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.igstAmount);

  List<InvoiceDocument> get recentDocuments {
    final sorted = [..._invoices]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.take(6).toList();
  }

  List<CustomerSalesSummary> get topCustomers {
    final map = <String, CustomerSalesSummary>{};
    for (final doc in _invoices) {
      if (doc.status == DocumentStatus.cancelled) continue;
      if (doc.type != DocumentType.invoice) continue;
      final key = doc.buyerName.trim().isEmpty ? 'Walk-in' : doc.buyerName.trim();
      final existing = map[key];
      if (existing == null) {
        map[key] = CustomerSalesSummary(
          customerName: key,
          documentCount: 1,
          totalAmount: doc.grandTotal,
          pendingAmount: doc.pendingAmount,
        );
      } else {
        map[key] = CustomerSalesSummary(
          customerName: key,
          documentCount: existing.documentCount + 1,
          totalAmount: existing.totalAmount + doc.grandTotal,
          pendingAmount: existing.pendingAmount + doc.pendingAmount,
        );
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return list.take(5).toList();
  }

  List<MonthlySalesPoint> get lastSixMonthsSales {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final points = <MonthlySalesPoint>[];
    for (int i = 5; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final matching = _invoices.where((d) =>
          d.type == DocumentType.invoice &&
          d.status != DocumentStatus.cancelled &&
          d.documentDate.year == m.year &&
          d.documentDate.month == m.month);
      final total = matching.fold<double>(0, (s, d) => s + d.grandTotal);
      points.add(MonthlySalesPoint(
        label: months[m.month - 1],
        month: m,
        total: total,
        count: matching.length,
      ));
    }
    return points;
  }

  // ---------------------------------------------------------------------------
  // Company Profile & Settings
  // ---------------------------------------------------------------------------

  Future<void> updateCompanyProfile(CompanyProfile profile) async {
    _companyProfile = profile;
    await _storage.saveCompanyProfile(profile);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    await _storage.saveSettings(settings);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Customers CRUD
  // ---------------------------------------------------------------------------

  Future<Customer> saveCustomer(Customer customer) async {
    final idx = _customers.indexWhere((c) => c.id == customer.id);
    if (idx >= 0) {
      _customers[idx] = customer;
    } else {
      _customers.add(customer);
    }
    _customers.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    await _storage.saveCustomers(_customers);
    notifyListeners();
    return customer;
  }

  Future<void> deleteCustomer(String id) async {
    _customers.removeWhere((c) => c.id == id);
    await _storage.saveCustomers(_customers);
    notifyListeners();
  }

  Customer? getCustomerById(String id) {
    for (final c in _customers) {
      if (c.id == id) return c;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Products CRUD
  // ---------------------------------------------------------------------------

  Future<Product> saveProduct(Product product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      _products[idx] = product;
    } else {
      _products.add(product);
    }
    _products.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    await _storage.saveProducts(_products);
    notifyListeners();
    return product;
  }

  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    await _storage.saveProducts(_products);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Invoices / Estimates / Quotations CRUD
  // ---------------------------------------------------------------------------

  String generateNextDocumentNumber(DocumentType type) {
    return DocumentNumbering.nextNumber(
      type: type,
      settings: _settings,
      existing: _invoices,
    );
  }

  InvoiceDocument? getInvoiceById(String id) {
    for (final doc in _invoices) {
      if (doc.id == id) return doc;
    }
    return null;
  }

  Future<InvoiceDocument> saveInvoice(InvoiceDocument document) async {
    final calculated = InvoiceCalculator.applyToDocument(document).copyWith(
      updatedAt: DateTime.now(),
    );
    final idx = _invoices.indexWhere((d) => d.id == calculated.id);
    if (idx >= 0) {
      _invoices[idx] = calculated;
    } else {
      _invoices.insert(0, calculated);
    }
    _invoices.sort((a, b) => b.documentDate.compareTo(a.documentDate));
    await _storage.saveInvoices(_invoices);
    notifyListeners();
    return calculated;
  }

  Future<InvoiceDocument> duplicateInvoice(InvoiceDocument original) async {
    final now = DateTime.now();
    final copy = original.copyWith(
      id: newId(),
      documentNumber: generateNextDocumentNumber(original.type),
      documentDate: now,
      status: DocumentStatus.draft,
      amountPaid: 0,
      items: original.items.map((item) => item.copyWith(id: newId())).toList(),
      specifications: original.specifications
          .map((spec) => spec.copyWith(id: newId()))
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
    return saveInvoice(copy);
  }

  Future<InvoiceDocument> convertToInvoice(InvoiceDocument source) async {
    final now = DateTime.now();
    final converted = source.copyWith(
      id: newId(),
      type: DocumentType.invoice,
      documentNumber: generateNextDocumentNumber(DocumentType.invoice),
      documentDate: now,
      status: DocumentStatus.pending,
      amountPaid: 0,
      items: source.items.map((item) => item.copyWith(id: newId())).toList(),
      specifications: source.specifications
          .map((spec) => spec.copyWith(id: newId()))
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
    return saveInvoice(converted);
  }

  Future<void> updateInvoiceStatus(
    String id,
    DocumentStatus status, {
    double? amountPaid,
  }) async {
    final doc = getInvoiceById(id);
    if (doc == null) return;
    final paid = amountPaid ??
        (status == DocumentStatus.paid
            ? doc.grandTotal
            : status == DocumentStatus.pending || status == DocumentStatus.draft
                ? 0.0
                : doc.amountPaid);
    await saveInvoice(doc.copyWith(status: status, amountPaid: paid));
  }

  Future<void> deleteInvoice(String id) async {
    _invoices.removeWhere((d) => d.id == id);
    await _storage.saveInvoices(_invoices);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Optional Sample Data & Reset (user-triggered from UI)
  // ---------------------------------------------------------------------------

  Future<void> loadSampleData() async {
    final now = DateTime.now();
    final profile = const CompanyProfile(
      name: 'Apex Steel & Fabrication Works',
      tagline: 'Precision Windows, Doors & Structural Fabrication',
      address: 'Industrial Estate Road, Plot No. 14',
      district: 'Ernakulam',
      state: 'Kerala',
      pinCode: '682030',
      email: 'sales@apexsteelfab.in',
      phone: '+91 98450 12345',
      gstin: '32AABCA1234F1Z5',
      stateCode: '32',
      bankName: 'State Bank of India',
      accountHolderName: 'Apex Steel & Fabrication Works',
      accountNumber: '39012345678',
      branch: 'Kakkanad Branch',
      ifsc: 'SBIN0008654',
      authorizedSignatory: 'Managing Partner',
      declaration: AppConstants.defaultDeclaration,
    );

    final c1 = Customer(
      id: newId(),
      name: 'Meridian Builders Pvt Ltd',
      address: '2nd Floor, Horizon Complex, MG Road',
      district: 'Ernakulam',
      state: 'Kerala',
      pinCode: '682016',
      phone: '+91 98471 22334',
      email: 'procurement@meridianbuilders.in',
      gstin: '32AACCM4567D1Z2',
      stateCode: '32',
      createdAt: now,
    );
    final c2 = Customer(
      id: newId(),
      name: 'Southern Infra Contractors',
      address: '44/12 Bypass Road, Peelamedu',
      district: 'Coimbatore',
      state: 'Tamil Nadu',
      pinCode: '641004',
      phone: '+91 94432 88990',
      email: 'accounts@southerninfra.in',
      gstin: '33AADCS9988E1Z8',
      stateCode: '33',
      createdAt: now,
    );

    final p1 = Product(
      id: newId(),
      name: 'Steel Window 100×135',
      description: 'TATA GI frame with safety grill & glass shutter',
      hsnSac: '7308',
      unit: 'NOS',
      defaultRate: 6850.10,
      defaultGstRate: 18,
      createdAt: now,
    );
    final p2 = Product(
      id: newId(),
      name: 'Steel Window 150×135',
      description: 'Double shutter heavy duty galvanized window',
      hsnSac: '7308',
      unit: 'NOS',
      defaultRate: 9400.00,
      defaultGstRate: 18,
      createdAt: now,
    );
    final p3 = Product(
      id: newId(),
      name: 'Ventilator 60×45',
      description: 'Standard GI ventilator with exhaust provision',
      hsnSac: '7308',
      unit: 'NOS',
      defaultRate: 2100.02,
      defaultGstRate: 18,
      createdAt: now,
    );

    final specs = [
      MaterialSpec(
        id: newId(),
        specification: 'Window Frame',
        details: 'TATA GALVANO / GI Section 1.2mm',
      ),
      MaterialSpec(
        id: newId(),
        specification: 'Glass Frame',
        details: 'TATA GI Pipe with 4mm plain glass',
      ),
      MaterialSpec(
        id: newId(),
        specification: 'Safety Grill',
        details: 'APOLLO SQ Pipe 10x10mm',
      ),
      MaterialSpec(
        id: newId(),
        specification: 'Finish & Packing',
        details: '2 Pack Epoxy Primer & Enamel Paint',
      ),
      MaterialSpec(
        id: newId(),
        specification: 'Payment Terms',
        details: '50% Advance with PO, balance before dispatch',
      ),
    ];

    final est1 = InvoiceCalculator.applyToDocument(
      InvoiceDocument(
        id: newId(),
        type: DocumentType.estimate,
        status: DocumentStatus.sent,
        documentNumber: 'EST-0001',
        documentDate: now.subtract(const Duration(days: 2)),
        poDate: now.subtract(const Duration(days: 2)),
        destination: 'Kochi Site',
        contactNumber: c1.phone,
        customerId: c1.id,
        buyerName: c1.name,
        buyerAddress: c1.address,
        buyerDistrict: c1.district,
        buyerState: c1.state,
        buyerPinCode: c1.pinCode,
        buyerPhone: c1.phone,
        buyerEmail: c1.email,
        buyerGstin: c1.gstin,
        buyerStateCode: c1.stateCode,
        items: [
          InvoiceItem(
            id: newId(),
            productId: p1.id,
            name: p1.name,
            description: p1.description,
            hsnSac: p1.hsnSac,
            quantity: 4,
            unit: p1.unit,
            rate: p1.defaultRate,
          ),
          InvoiceItem(
            id: newId(),
            productId: p2.id,
            name: p2.name,
            description: p2.description,
            hsnSac: p2.hsnSac,
            quantity: 1,
            unit: p2.unit,
            rate: p2.defaultRate,
          ),
          InvoiceItem(
            id: newId(),
            productId: p3.id,
            name: p3.name,
            description: p3.description,
            hsnSac: p3.hsnSac,
            quantity: 2,
            unit: p3.unit,
            rate: p3.defaultRate,
          ),
        ],
        specifications: specs,
        gstMode: GstMode.none,
        gstRate: 0,
        applyRoundOff: true,
        createdAt: now,
        updatedAt: now,
      ),
    );

    final inv1 = InvoiceCalculator.applyToDocument(
      InvoiceDocument(
        id: newId(),
        type: DocumentType.invoice,
        status: DocumentStatus.paid,
        documentNumber: 'INV-0001',
        documentDate: now.subtract(const Duration(days: 15)),
        poNumber: 'PO-MB-2026-18',
        poDate: now.subtract(const Duration(days: 22)),
        destination: 'Edappally, Kochi',
        contactNumber: c1.phone,
        customerId: c1.id,
        buyerName: c1.name,
        buyerAddress: c1.address,
        buyerDistrict: c1.district,
        buyerState: c1.state,
        buyerPinCode: c1.pinCode,
        buyerPhone: c1.phone,
        buyerEmail: c1.email,
        buyerGstin: c1.gstin,
        buyerStateCode: c1.stateCode,
        items: [
          InvoiceItem(
            id: newId(),
            productId: p1.id,
            name: p1.name,
            description: p1.description,
            hsnSac: p1.hsnSac,
            quantity: 6,
            unit: p1.unit,
            rate: p1.defaultRate,
          ),
          InvoiceItem(
            id: newId(),
            productId: p3.id,
            name: p3.name,
            description: p3.description,
            hsnSac: p3.hsnSac,
            quantity: 4,
            unit: p3.unit,
            rate: p3.defaultRate,
          ),
        ],
        specifications: specs,
        gstMode: GstMode.cgstSgst,
        gstRate: 18,
        applyRoundOff: true,
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
    );

    final inv2 = InvoiceCalculator.applyToDocument(
      InvoiceDocument(
        id: newId(),
        type: DocumentType.invoice,
        status: DocumentStatus.partiallyPaid,
        documentNumber: 'INV-0002',
        documentDate: now.subtract(const Duration(days: 4)),
        poNumber: 'SI/26-27/091',
        poDate: now.subtract(const Duration(days: 9)),
        destination: 'Coimbatore',
        contactNumber: c2.phone,
        customerId: c2.id,
        buyerName: c2.name,
        buyerAddress: c2.address,
        buyerDistrict: c2.district,
        buyerState: c2.state,
        buyerPinCode: c2.pinCode,
        buyerPhone: c2.phone,
        buyerEmail: c2.email,
        buyerGstin: c2.gstin,
        buyerStateCode: c2.stateCode,
        items: [
          InvoiceItem(
            id: newId(),
            productId: p2.id,
            name: p2.name,
            description: p2.description,
            hsnSac: p2.hsnSac,
            quantity: 5,
            unit: p2.unit,
            rate: p2.defaultRate,
          ),
        ],
        specifications: specs,
        discountType: DiscountType.percentage,
        discountValue: 5,
        gstMode: GstMode.igst,
        gstRate: 18,
        applyRoundOff: true,
        amountPaid: 25000,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
      ),
    );

    _companyProfile = profile;
    _customers = [c1, c2];
    _products = [p1, p2, p3];
    _invoices = [
      est1,
      inv2,
      inv1.copyWith(amountPaid: inv1.grandTotal),
    ]..sort((a, b) => b.documentDate.compareTo(a.documentDate));

    await Future.wait([
      _storage.saveCompanyProfile(_companyProfile),
      _storage.saveCustomers(_customers),
      _storage.saveProducts(_products),
      _storage.saveInvoices(_invoices),
    ]);
    notifyListeners();
  }

  Future<void> clearAllBusinessData() async {
    await _storage.clearBusinessData();
    _companyProfile = const CompanyProfile();
    _customers = [];
    _products = [];
    _invoices = [];
    notifyListeners();
  }
}
