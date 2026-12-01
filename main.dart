import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0xFF0F172A),
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0F172A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const PocketLedgerApp());
}

class PocketLedgerApp extends StatelessWidget {
  const PocketLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketLedger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: const Color(0xFF3B82F6),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF10B981),
          surface: Color(0xFF1E293B),
          error: Color(0xFFEF4444),
        ),
        useMaterial3: true,
      ),
      home: const BudgetHomeScreen(),
    );
  }
}

class BudgetAccount {
  String id;
  String name;
  String kind; // 'everyday', 'savings', 'investing'
  int colorValue;

  BudgetAccount({
    required this.id,
    required this.name,
    required this.kind,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'kind': kind,
        'colorValue': colorValue,
      };

  factory BudgetAccount.fromJson(Map<String, dynamic> json) {
    return BudgetAccount(
      id: json['id']?.toString() ?? 'acc_card',
      name: json['name']?.toString() ?? 'Day-to-Day Card',
      kind: json['kind']?.toString() ?? 'everyday',
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF3B82F6,
    );
  }
}

class BudgetCategory {
  String id;
  String name;
  double limit;
  int colorValue;
  bool rolloverEnabled;

  BudgetCategory({
    required this.id,
    required this.name,
    required this.limit,
    required this.colorValue,
    this.rolloverEnabled = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'limit': limit,
        'colorValue': colorValue,
        'rolloverEnabled': rolloverEnabled,
      };

  factory BudgetCategory.fromJson(Map<String, dynamic> json) {
    return BudgetCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Category',
      limit: (json['limit'] as num?)?.toDouble() ?? 0.0,
      colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF3B82F6,
      rolloverEnabled: json['rolloverEnabled'] == true,
    );
  }
}

class BudgetTransaction {
  String id;
  String type; // 'expense', 'income', or 'transfer'
  double amount;
  String date;
  String note;
  String rawDescription;
  String? categoryId;
  String accountId;
  String? toAccountId; // Used when type == 'transfer'
  int createdAt;

  BudgetTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
    this.rawDescription = '',
    this.categoryId,
    this.accountId = 'acc_card',
    this.toAccountId,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'date': date,
        'note': note,
        'rawDescription': rawDescription,
        'categoryId': categoryId,
        'accountId': accountId,
        'toAccountId': toAccountId,
        'createdAt': createdAt,
      };

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) {
    return BudgetTransaction(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'expense',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date']?.toString() ?? '2026-11-01',
      note: json['note']?.toString() ?? '',
      rawDescription: json['rawDescription']?.toString() ?? '',
      categoryId: json['categoryId']?.toString(),
      accountId: json['accountId']?.toString() ?? 'acc_card',
      toAccountId: json['toAccountId']?.toString(),
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }
}

class RecurringTemplate {
  String id;
  String type;
  double amount;
  String note;
  String? categoryId;
  String accountId;
  String? toAccountId;

  RecurringTemplate({
    required this.id,
    required this.type,
    required this.amount,
    required this.note,
    this.categoryId,
    this.accountId = 'acc_card',
    this.toAccountId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'amount': amount,
        'note': note,
        'categoryId': categoryId,
        'accountId': accountId,
        'toAccountId': toAccountId,
      };

  factory RecurringTemplate.fromJson(Map<String, dynamic> json) {
    return RecurringTemplate(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'expense',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      note: json['note']?.toString() ?? '',
      categoryId: json['categoryId']?.toString(),
      accountId: json['accountId']?.toString() ?? 'acc_card',
      toAccountId: json['toAccountId']?.toString(),
    );
  }
}

class MerchantRule {
  String id;
  String keyword;
  String cleanName;
  String type; // 'expense', 'income', or 'transfer'
  String? categoryId;
  String? toAccountId;
  bool ignoreTransfer;

  MerchantRule({
    required this.id,
    required this.keyword,
    required this.cleanName,
    required this.type,
    this.categoryId,
    this.toAccountId,
    this.ignoreTransfer = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'keyword': keyword,
        'cleanName': cleanName,
        'type': type,
        'categoryId': categoryId,
        'toAccountId': toAccountId,
        'ignoreTransfer': ignoreTransfer,
      };

  factory MerchantRule.fromJson(Map<String, dynamic> json) {
    return MerchantRule(
      id: json['id']?.toString() ?? '',
      keyword: json['keyword']?.toString().toUpperCase() ?? '',
      cleanName: json['cleanName']?.toString() ?? '',
      type: json['type']?.toString() ?? 'expense',
      categoryId: json['categoryId']?.toString(),
      toAccountId: json['toAccountId']?.toString(),
      ignoreTransfer: json['ignoreTransfer'] == true,
    );
  }
}

class ParsedStatementItem {
  final String date;
  final String rawDescription;
  String cleanName;
  String type; // 'expense', 'income', or 'transfer'
  final double amount;
  String? categoryId;
  String? toAccountId;
  bool matchedRule;
  bool rememberRule;
  String ruleKeyword;
  bool includeInImport;
  bool selectedForBatch;

  ParsedStatementItem({
    required this.date,
    required this.rawDescription,
    required this.cleanName,
    required this.type,
    required this.amount,
    this.categoryId,
    this.toAccountId,
    this.matchedRule = false,
    this.rememberRule = true,
    required this.ruleKeyword,
    this.includeInImport = true,
    this.selectedForBatch = false,
  });
}

class DetectedSubscription {
  final String merchantName;
  final double averageAmount;
  final int occurrences;
  final String cadence;
  final String lastDate;

  DetectedSubscription({
    required this.merchantName,
    required this.averageAmount,
    required this.occurrences,
    required this.cadence,
    required this.lastDate,
  });
}

class PieSliceData {
  final String id;
  final String label;
  final double amount;
  final Color color;

  PieSliceData({
    required this.id,
    required this.label,
    required this.amount,
    required this.color,
  });
}

class DonutChartPainter extends CustomPainter {
  final List<PieSliceData> slices;
  final int? selectedIndex;

  DonutChartPainter({
    required this.slices,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = slices.fold(0.0, (sum, s) => sum + s.amount);
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double outerRadius = math.min(size.width, size.height) / 2 - 8;
    final double innerRadius = outerRadius * 0.58;

    if (total <= 0 || slices.isEmpty) {
      final Paint emptyPaint = Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerRadius - innerRadius;
      canvas.drawCircle(
        center,
        (outerRadius + innerRadius) / 2,
        emptyPaint,
      );
      return;
    }

    double startAngle = -math.pi / 2;
    for (int i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final double sweepAngle = (slice.amount / total) * 2 * math.pi;
      final bool isSelected = selectedIndex == i;
      final double radiusBump = isSelected ? 6.0 : 0.0;
      final double rOut = outerRadius + radiusBump;
      final double rIn = innerRadius;

      final Paint paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.fill;

      final Path path = Path();
      final Rect outerRect = Rect.fromCircle(center: center, radius: rOut);
      final Rect innerRect = Rect.fromCircle(center: center, radius: rIn);

      if (slices.length == 1) {
        path.addOval(outerRect);
        path.addOval(innerRect);
        path.fillType = PathFillType.evenOdd;
      } else {
        final double gap = 0.025;
        final double adjStart = startAngle + gap / 2;
        final double adjSweep = math.max(0.01, sweepAngle - gap);
        path.moveTo(
          center.dx + rIn * math.cos(adjStart),
          center.dy + rIn * math.sin(adjStart),
        );
        path.lineTo(
          center.dx + rOut * math.cos(adjStart),
          center.dy + rOut * math.sin(adjStart),
        );
        path.arcTo(outerRect, adjStart, adjSweep, false);
        path.lineTo(
          center.dx + rIn * math.cos(adjStart + adjSweep),
          center.dy + rIn * math.sin(adjStart + adjSweep),
        );
        path.arcTo(innerRect, adjStart + adjSweep, -adjSweep, false);
        path.close();
      }

      canvas.drawPath(path, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant DonutChartPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

class BudgetHomeScreen extends StatefulWidget {
  const BudgetHomeScreen({super.key});

  @override
  State<BudgetHomeScreen> createState() => _BudgetHomeScreenState();
}

class _BudgetHomeScreenState extends State<BudgetHomeScreen> {
  static const String storageKey = 'pocketledger_native_v4';
  static const String legacyStorageKeyV3 = 'pocketledger_native_v3';
  static const String legacyStorageKeyV2 = 'pocketledger_native_v2';
  static const String legacyStorageKeyV1 = 'pocketledger_native_v1';

  static const List<int> paletteColors = [
    0xFF10B981,
    0xFF3B82F6,
    0xFFF59E0B,
    0xFF8B5CF6,
    0xFFEC4899,
    0xFF06B6D4,
    0xFFEF4444,
    0xFF84CC16,
    0xFFF97316,
    0xFF64748B,
  ];

  int _currentTabIndex = 0;
  late String _activeYearMonth;
  bool _isLoading = true;
  bool _isParsingPdf = false;

  String _periodMode = 'calendar';
  int _payCycleStartDay = 15;

  // 'all' or specific accountId
  String _selectedAccountFilter = 'all';
  int? _selectedPieSliceIndex;

  List<BudgetAccount> _accounts = [];
  List<BudgetCategory> _categories = [];
  List<BudgetTransaction> _transactions = [];
  List<RecurringTemplate> _recurring = [];
  List<MerchantRule> _merchantRules = [];

  String _searchQuery = '';
  String _filterType = 'all';
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedHistoryIds = {};

  String? _editingCategoryId;
  final TextEditingController _catNameController = TextEditingController();
  final TextEditingController _catLimitController = TextEditingController();
  int _selectedCatColor = paletteColors[0];
  bool _selectedCatRollover = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _activeYearMonth =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _catNameController.dispose();
    _catLimitController.dispose();
    super.dispose();
  }

  List<BudgetAccount> _getDefaultAccounts() {
    return [
      BudgetAccount(
        id: 'acc_card',
        name: 'Day-to-Day Card',
        kind: 'everyday',
        colorValue: 0xFF3B82F6,
      ),
      BudgetAccount(
        id: 'acc_savings',
        name: 'Savings',
        kind: 'savings',
        colorValue: 0xFF10B981,
      ),
      BudgetAccount(
        id: 'acc_investing',
        name: 'Investing',
        kind: 'investing',
        colorValue: 0xFF06B6D4,
      ),
    ];
  }

  List<BudgetCategory> _getDefaultCategories() {
    return [
      BudgetCategory(
        id: 'cat_groceries',
        name: 'Groceries',
        limit: 800.0,
        colorValue: 0xFF10B981,
        rolloverEnabled: true,
      ),
      BudgetCategory(
        id: 'cat_bills',
        name: 'Utilities & Bills',
        limit: 450.0,
        colorValue: 0xFF3B82F6,
        rolloverEnabled: false,
      ),
      BudgetCategory(
        id: 'cat_transport',
        name: 'Fuel & Transport',
        limit: 300.0,
        colorValue: 0xFFF59E0B,
        rolloverEnabled: false,
      ),
      BudgetCategory(
        id: 'cat_kids',
        name: 'Family & Kids',
        limit: 400.0,
        colorValue: 0xFF8B5CF6,
        rolloverEnabled: true,
      ),
      BudgetCategory(
        id: 'cat_dining',
        name: 'Dining & Takeaway',
        limit: 200.0,
        colorValue: 0xFFEC4899,
        rolloverEnabled: false,
      ),
      BudgetCategory(
        id: 'cat_misc',
        name: 'Discretionary / Misc',
        limit: 250.0,
        colorValue: 0xFF64748B,
        rolloverEnabled: false,
      ),
    ];
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String? raw = prefs.getString(storageKey);
      raw ??= prefs.getString(legacyStorageKeyV3);
      raw ??= prefs.getString(legacyStorageKeyV2);
      raw ??= prefs.getString(legacyStorageKeyV1);

      if (raw == null || raw.isEmpty) {
        setState(() {
          _accounts = _getDefaultAccounts();
          _categories = _getDefaultCategories();
          _transactions = [];
          _recurring = [];
          _merchantRules = [];
          _isLoading = false;
        });
        await _saveData();
        return;
      }

      final Map<String, dynamic> decoded = jsonDecode(raw);
      final List<dynamic> accList = decoded['accounts'] ?? [];
      final List<dynamic> catList = decoded['categories'] ?? [];
      final List<dynamic> txList = decoded['transactions'] ?? [];
      final List<dynamic> recList = decoded['recurring'] ?? [];
      final List<dynamic> ruleList = decoded['merchantRules'] ?? [];
      final String savedMode = decoded['periodMode']?.toString() ?? 'calendar';
      final int savedCycleDay =
          (decoded['payCycleStartDay'] as num?)?.toInt() ?? 15;

      setState(() {
        _accounts = accList
            .map((e) => BudgetAccount.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (_accounts.isEmpty) {
          _accounts = _getDefaultAccounts();
        }
        _categories = catList
            .map((e) => BudgetCategory.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (_categories.isEmpty) {
          _categories = _getDefaultCategories();
        }
        _transactions = txList
            .map((e) =>
                BudgetTransaction.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _recurring = recList
            .map((e) =>
                RecurringTemplate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _merchantRules = ruleList
            .map((e) => MerchantRule.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _periodMode = (savedMode == 'paycycle') ? 'paycycle' : 'calendar';
        _payCycleStartDay = savedCycleDay.clamp(1, 28);
        _alignActiveMonthToToday();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _accounts = _getDefaultAccounts();
        _categories = _getDefaultCategories();
        _transactions = [];
        _recurring = [];
        _merchantRules = [];
        _isLoading = false;
      });
    }
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'accounts': _accounts.map((e) => e.toJson()).toList(),
      'categories': _categories.map((e) => e.toJson()).toList(),
      'transactions': _transactions.map((e) => e.toJson()).toList(),
      'recurring': _recurring.map((e) => e.toJson()).toList(),
      'merchantRules': _merchantRules.map((e) => e.toJson()).toList(),
      'periodMode': _periodMode,
      'payCycleStartDay': _payCycleStartDay,
    });
    await prefs.setString(storageKey, payload);
  }

  String _formatCurrency(double value) {
    final bool isNeg = value < 0;
    final double absVal = value.abs();
    final String fixed = absVal.toStringAsFixed(2);
    final List<String> parts = fixed.split('.');
    final String intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '${isNeg ? '-' : ''}\$$intPart.${parts[1]}';
  }

  String _isoDate(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  (DateTime start, DateTime end) _getActivePeriodRange() {
    final parts = _activeYearMonth.split('-');
    final int year = int.tryParse(parts[0]) ?? 2026;
    final int month = int.tryParse(parts[1]) ?? 1;

    if (_periodMode == 'paycycle') {
      final int cycleDay = _payCycleStartDay.clamp(1, 28);
      final start = DateTime(year, month, cycleDay);
      final end = DateTime(year, month + 1, cycleDay - 1);
      return (start, end);
    }

    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    return (start, end);
  }

  String _formatActivePeriodLabel() {
    final (start, end) = _getActivePeriodRange();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    if (_periodMode == 'paycycle') {
      return '${start.day} ${months[start.month - 1]} – ${end.day} ${months[end.month - 1]}';
    }
    return '${months[start.month - 1]} ${start.year}';
  }

  void _shiftMonth(int delta) {
    final parts = _activeYearMonth.split('-');
    final int year = int.tryParse(parts[0]) ?? 2026;
    final int month = int.tryParse(parts[1]) ?? 1;
    final DateTime shifted = DateTime(year, month + delta, 1);
    setState(() {
      _activeYearMonth =
          '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}';
      _selectedPieSliceIndex = null;
    });
  }

  String _todayString() {
    return _isoDate(DateTime.now());
  }

  String _periodKeyForDate(String dateStr) {
    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) {
      return dateStr.length >= 7 ? dateStr.substring(0, 7) : _activeYearMonth;
    }
    DateTime anchor = DateTime(parsed.year, parsed.month, 1);
    if (_periodMode == 'paycycle' &&
        parsed.day < _payCycleStartDay.clamp(1, 28)) {
      anchor = DateTime(parsed.year, parsed.month - 1, 1);
    }
    return '${anchor.year}-${anchor.month.toString().padLeft(2, '0')}';
  }

  void _alignActiveMonthToToday() {
    _activeYearMonth = _periodKeyForDate(_todayString());
  }

  bool _isDateInActivePeriod(String dateStr) {
    final parsed = DateTime.tryParse(dateStr);
    if (parsed == null) return dateStr.startsWith(_activeYearMonth);
    final dayOnly = DateTime(parsed.year, parsed.month, parsed.day);
    final (start, end) = _getActivePeriodRange();
    return !dayOnly.isBefore(start) && !dayOnly.isAfter(end);
  }

  List<BudgetTransaction> _getPeriodTransactions() {
    final list = _transactions.where((t) {
      if (!_isDateInActivePeriod(t.date)) return false;
      if (_selectedAccountFilter == 'all') return true;
      return t.accountId == _selectedAccountFilter ||
          t.toAccountId == _selectedAccountFilter;
    }).toList();
    list.sort((a, b) {
      final int cmp = b.date.compareTo(a.date);
      if (cmp != 0) return cmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  BudgetAccount _getAccountById(String? id) {
    if (id != null) {
      for (final a in _accounts) {
        if (a.id == id) return a;
      }
    }
    return _accounts.isNotEmpty
        ? _accounts.first
        : BudgetAccount(
            id: 'acc_card',
            name: 'Day-to-Day Card',
            kind: 'everyday',
            colorValue: 0xFF3B82F6,
          );
  }

  double _getCategoryRollover(BudgetCategory cat) {
    if (!cat.rolloverEnabled || cat.limit <= 0) return 0.0;
    if (_transactions.isEmpty) return 0.0;
    final (start, _) = _getActivePeriodRange();
    final String startStr = _isoDate(start);

    String earliest = _transactions.first.date;
    for (final t in _transactions) {
      if (t.date.compareTo(earliest) < 0) earliest = t.date;
    }
    if (earliest.compareTo(startStr) >= 0) return 0.0;

    DateTime cursor = DateTime(start.year, start.month - 6, start.day);
    double carry = 0.0;

    while (cursor.isBefore(start)) {
      final DateTime next = DateTime(cursor.year, cursor.month + 1, start.day);
      final DateTime periodEnd = DateTime(next.year, next.month, next.day - 1);
      final String sStr = _isoDate(cursor);
      final String eStr = _isoDate(periodEnd);

      if (eStr.compareTo(earliest) >= 0) {
        final double spent = _transactions
            .where((t) =>
                t.type == 'expense' &&
                t.categoryId == cat.id &&
                (_selectedAccountFilter == 'all' ||
                    t.accountId == _selectedAccountFilter) &&
                t.date.compareTo(sStr) >= 0 &&
                t.date.compareTo(eStr) <= 0)
            .fold(0.0, (sum, t) => sum + t.amount);
        final double leftOver =
            (cat.limit - spent).clamp(0.0, cat.limit * 2).toDouble();
        carry += leftOver;
      }
      cursor = next;
    }

    return carry;
  }

  double _getPreviousMonthCategorySpend(String categoryId) {
    final (start, _) = _getActivePeriodRange();
    final prevStart = DateTime(start.year, start.month - 1, start.day);
    final prevEnd = DateTime(start.year, start.month, start.day - 1);
    final String sStr = _isoDate(prevStart);
    final String eStr = _isoDate(prevEnd);

    return _transactions
        .where((t) =>
            t.type == 'expense' &&
            t.categoryId == categoryId &&
            (_selectedAccountFilter == 'all' ||
                t.accountId == _selectedAccountFilter) &&
            t.date.compareTo(sStr) >= 0 &&
            t.date.compareTo(eStr) <= 0)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  List<DetectedSubscription> _detectSubscriptions() {
    final Map<String, List<BudgetTransaction>> byMerchant = {};
    for (final tx in _transactions.where((t) => t.type == 'expense')) {
      final key = tx.note.trim().toLowerCase();
      if (key.isEmpty) continue;
      byMerchant.putIfAbsent(key, () => []).add(tx);
    }

    final List<DetectedSubscription> found = [];
    byMerchant.forEach((key, txs) {
      if (txs.length < 2) return;
      txs.sort((a, b) => a.date.compareTo(b.date));

      final double avg =
          txs.fold(0.0, (sum, t) => sum + t.amount) / txs.length;
      if (avg <= 0) return;

      final bool similarAmounts =
          txs.every((t) => (t.amount - avg).abs() / avg <= 0.20);
      if (!similarAmounts) return;

      final dates = txs
          .map((t) => DateTime.tryParse(t.date))
          .whereType<DateTime>()
          .toList();
      if (dates.length < 2) return;

      int totalDays = 0;
      int gaps = 0;
      for (int i = 1; i < dates.length; i++) {
        final diff = dates[i].difference(dates[i - 1]).inDays.abs();
        if (diff > 0) {
          totalDays += diff;
          gaps++;
        }
      }
      if (gaps == 0) return;

      final double avgGap = totalDays / gaps;
      String? cadence;
      if (avgGap >= 5 && avgGap <= 9) {
        cadence = 'Weekly';
      } else if (avgGap >= 12 && avgGap <= 17) {
        cadence = 'Fortnightly';
      } else if (avgGap >= 25 && avgGap <= 36) {
        cadence = 'Monthly';
      }

      if (cadence != null) {
        found.add(
          DetectedSubscription(
            merchantName: txs.last.note,
            averageAmount: avg,
            occurrences: txs.length,
            cadence: cadence,
            lastDate: txs.last.date,
          ),
        );
      }
    });

    found.sort((a, b) => b.averageAmount.compareTo(a.averageAmount));
    return found;
  }

  BudgetCategory _getCategoryById(String? id) {
    if (id == null) {
      return BudgetCategory(
        id: 'other',
        name: 'Other',
        limit: 0,
        colorValue: 0xFF64748B,
      );
    }
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return BudgetCategory(
      id: 'other',
      name: 'Other',
      limit: 0,
      colorValue: 0xFF64748B,
    );
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ===========================================================================
  // ACCOUNT-AWARE BANKWEST PDF STATEMENT IMPORTER
  // ===========================================================================

  Future<void> _openAccountUploadPicker() async {
    String chosenAccountId = _selectedAccountFilter != 'all'
        ? _selectedAccountFilter
        : (_accounts.isNotEmpty ? _accounts.first.id : 'acc_card');

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Which Account Is This Statement For?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Select the account so transactions land in the right bucket and internal transfers don’t inflate your spending.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 14),
                  ..._accounts.map((acc) {
                    final bool isSel = chosenAccountId == acc.id;
                    IconData icon = Icons.credit_card;
                    if (acc.kind == 'savings') icon = Icons.savings_outlined;
                    if (acc.kind == 'investing') icon = Icons.trending_up;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () =>
                            setModalState(() => chosenAccountId = acc.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? Color(acc.colorValue).withValues(alpha: 0.18)
                                : const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel
                                  ? Color(acc.colorValue)
                                  : const Color(0xFF334155),
                              width: isSel ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, color: Color(acc.colorValue)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  acc.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (isSel)
                                Icon(
                                  Icons.check_circle,
                                  color: Color(acc.colorValue),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _pickAndParsePdfStatement(targetAccountId: chosenAccountId);
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: Text(
                      'Choose PDF for ${_getAccountById(chosenAccountId).name}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickAndParsePdfStatement({
    required String targetAccountId,
  }) async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      setState(() => _isParsingPdf = true);

      final PlatformFile pickedFile = result.files.first;
      final Uint8List? bytes = pickedFile.bytes;

      if (bytes == null || bytes.isEmpty) {
        setState(() => _isParsingPdf = false);
        _showSnack('Could not read PDF bytes in this browser/session.');
        return;
      }

      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final String fullText = extractor.extractText();
      document.dispose();

      final List<ParsedStatementItem> parsed = _parseBankwestText(
        fullText,
        targetAccountId: targetAccountId,
      );

      setState(() => _isParsingPdf = false);

      if (parsed.isEmpty) {
        _showSnack(
          'No transactions found in this PDF. Make sure it is a digital Bankwest eStatement.',
        );
        return;
      }

      if (!mounted) return;
      _openStatementReviewSheet(parsed, targetAccountId: targetAccountId);
    } catch (e) {
      setState(() => _isParsingPdf = false);
      _showSnack('Error reading PDF: $e');
    }
  }

  String _normalizeDescription(String rawDesc) {
    String cleaned = rawDesc.toUpperCase();
    cleaned = cleaned.replaceAll(
      RegExp(
        r'\b(VISA PURCHASE|EFTPOS PURCHASE|DIRECT DEBIT|DIRECT CREDIT|IB BPAY|IB PAYMENT|OSKO PAYMENT|PAYID|TRANSFER TO|TRANSFER FROM|AUTHORISATION ONLY|CARD \d+|VALUE DATE:? \d{2}/\d{2}/\d{2,4}|\d{2}:\d{2}(AM|PM)?)\b',
      ),
      ' ',
    );
    cleaned = cleaned.replaceAll(RegExp(r'\b\d{4,}\b'), ' ');
    cleaned =
        cleaned.replaceAll(RegExp(r'\b\d{1,2}[/-]\d{1,2}([/-]\d{2,4})?\b'), ' ');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (cleaned.isEmpty) {
      return rawDesc.replaceAll(RegExp(r'\s+'), ' ').trim().toUpperCase();
    }
    final words = cleaned.split(' ').where((w) => w.length > 1).toList();
    if (words.isEmpty) return cleaned;
    return words.join(' ');
  }

  String _extractSuggestedKeyword(String rawDesc) {
    final words = _normalizeDescription(rawDesc).split(' ');
    return words.take(3).join(' ');
  }

  String _toTitleCase(String input) {
    if (input.isEmpty) return input;
    return input
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  MerchantRule? _matchMerchantRule(String rawDesc) {
    final upper = rawDesc.toUpperCase();
    final normalized = _normalizeDescription(rawDesc);
    final sortedRules = List<MerchantRule>.from(_merchantRules)
      ..sort((a, b) => b.keyword.length.compareTo(a.keyword.length));
    for (final rule in sortedRules) {
      if (rule.keyword.isEmpty) continue;
      if (upper.contains(rule.keyword) || normalized.contains(rule.keyword)) {
        return rule;
      }
    }
    return null;
  }

  String? _defaultDestinationAccount(String sourceAccountId) {
    for (final acc in _accounts) {
      if (acc.id != sourceAccountId && acc.kind == 'savings') return acc.id;
    }
    for (final acc in _accounts) {
      if (acc.id != sourceAccountId) return acc.id;
    }
    return null;
  }

  List<ParsedStatementItem> _parseBankwestText(
    String rawText, {
    required String targetAccountId,
  }) {
    final List<ParsedStatementItem> results = [];
    final lines = rawText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    int fallbackYear = DateTime.now().year;
    final yearMatch = RegExp(r'\b(202\d)\b').firstMatch(rawText);
    if (yearMatch != null) {
      fallbackYear = int.tryParse(yearMatch.group(1)!) ?? fallbackYear;
    }

    const monthMap = {
      'JAN': 1,
      'FEB': 2,
      'MAR': 3,
      'APR': 4,
      'MAY': 5,
      'JUN': 6,
      'JUL': 7,
      'AUG': 8,
      'SEP': 9,
      'OCT': 10,
      'NOV': 11,
      'DEC': 12,
    };

    final RegExp bwTextDateRegex = RegExp(
      r'^(\d{1,2})\s+(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)(?:\s+(\d{4}|\d{2})(?![\d.,]))?\b\s*(.*)$',
      caseSensitive: false,
    );
    final RegExp bwSlashDateRegex = RegExp(
      r'^(\d{1,2})/(\d{1,2})(?:/(\d{2,4}))?\b\s*(.*)$',
    );
    final RegExp amountRegex = RegExp(r'(-?\$?\d+(?:,\d{3})*\.\d{2})');

    String? currentDateIso;
    StringBuffer currentDescBuffer = StringBuffer();
    List<double> currentAmounts = [];
    double? previousBalance;

    void flushEntry() {
      if (currentDateIso == null || currentAmounts.isEmpty) {
        currentDateIso = null;
        currentDescBuffer.clear();
        currentAmounts.clear();
        return;
      }

      String desc =
          currentDescBuffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      final String upperDesc = desc.toUpperCase();

      if (upperDesc.contains('OPENING BALANCE') ||
          upperDesc.contains('CLOSING BALANCE') ||
          upperDesc.contains('BROUGHT FORWARD') ||
          upperDesc.contains('CARRIED FORWARD') ||
          upperDesc.contains('TOTAL DEBITS') ||
          upperDesc.contains('TOTAL CREDITS')) {
        if (currentAmounts.isNotEmpty) {
          previousBalance = currentAmounts.last;
        }
        currentDateIso = null;
        currentDescBuffer.clear();
        currentAmounts.clear();
        return;
      }

      if (upperDesc.contains('AUTHORISATION ONLY')) {
        currentDateIso = null;
        currentDescBuffer.clear();
        currentAmounts.clear();
        return;
      }

      double txAmount = 0.0;
      String txType = 'expense';

      if (currentAmounts.length >= 2) {
        final double candidateAmount =
            currentAmounts[currentAmounts.length - 2].abs();
        final double newBalance = currentAmounts.last;
        txAmount = candidateAmount;

        if (previousBalance != null) {
          final double diff = newBalance - previousBalance!;
          if ((diff - candidateAmount).abs() < 0.05) {
            txType = _inferCreditType(upperDesc, targetAccountId);
          } else if ((diff + candidateAmount).abs() < 0.05) {
            txType = _inferDebitType(upperDesc);
          } else {
            txType = _inferTypeFromKeywords(upperDesc, targetAccountId);
          }
        } else {
          txType = _inferTypeFromKeywords(upperDesc, targetAccountId);
        }
        previousBalance = newBalance;
      } else {
        final double singleVal = currentAmounts.first;
        txAmount = singleVal.abs();
        if (singleVal < 0) {
          txType = _inferDebitType(upperDesc);
        } else {
          txType = _inferTypeFromKeywords(upperDesc, targetAccountId);
        }
      }

      if (txAmount > 0 && desc.isNotEmpty) {
        final MerchantRule? matched = _matchMerchantRule(desc);
        final String suggestedKw = _extractSuggestedKeyword(desc);
        final String cleanTitle =
            matched != null && matched.cleanName.isNotEmpty
                ? matched.cleanName
                : _toTitleCase(suggestedKw);

        final String finalType = matched?.type ?? txType;
        String? catId = matched?.categoryId;
        if (finalType == 'expense' &&
            (catId == null || !_categories.any((c) => c.id == catId))) {
          catId = _categories.isNotEmpty ? _categories.first.id : null;
        }

        String? toAccId = matched?.toAccountId;
        if (finalType == 'transfer' &&
            (toAccId == null || !_accounts.any((a) => a.id == toAccId))) {
          toAccId = _defaultDestinationAccount(targetAccountId);
        }

        // Prevent duplicate import if the matching transfer was already logged
        // from the counterpart account's statement on the same date & amount.
        final bool alreadyImported = _transactions.any(
          (t) =>
              t.date == currentDateIso &&
              (t.amount - txAmount).abs() < 0.01 &&
              ((t.accountId == targetAccountId &&
                      (t.rawDescription == desc || t.note == cleanTitle)) ||
                  (t.type == 'transfer' && t.toAccountId == targetAccountId)),
        );

        final bool isIgnoredTransfer = matched?.ignoreTransfer == true;

        results.add(
          ParsedStatementItem(
            date: currentDateIso!,
            rawDescription: desc,
            cleanName: cleanTitle,
            type: finalType,
            amount: txAmount,
            categoryId: finalType == 'expense' ? catId : null,
            toAccountId: finalType == 'transfer' ? toAccId : null,
            matchedRule: matched != null,
            rememberRule: matched == null && !alreadyImported,
            ruleKeyword: matched?.keyword ?? suggestedKw,
            includeInImport: !alreadyImported && !isIgnoredTransfer,
            selectedForBatch: false,
          ),
        );
      }

      currentDateIso = null;
      currentDescBuffer.clear();
      currentAmounts.clear();
    }

    for (final line in lines) {
      if (line.startsWith('Page ') ||
          line.startsWith('BSB Number') ||
          line.startsWith('Account Number') ||
          line.startsWith('Date Particulars')) {
        continue;
      }

      String? parsedDate;
      String remainder = '';

      final mText = bwTextDateRegex.firstMatch(line);
      if (mText != null) {
        final int day = int.parse(mText.group(1)!);
        final int month = monthMap[mText.group(2)!.toUpperCase()] ?? 1;
        int year = fallbackYear;
        if (mText.group(3) != null) {
          final int yRaw = int.parse(mText.group(3)!);
          year = yRaw < 100 ? 2000 + yRaw : yRaw;
          fallbackYear = year;
        }
        parsedDate =
            '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
        remainder = mText.group(4) ?? '';
      } else {
        final mSlash = bwSlashDateRegex.firstMatch(line);
        if (mSlash != null) {
          final int day = int.parse(mSlash.group(1)!);
          final int month = int.parse(mSlash.group(2)!);
          if (day >= 1 && day <= 31 && month >= 1 && month <= 12) {
            int year = fallbackYear;
            if (mSlash.group(3) != null) {
              final int yRaw = int.parse(mSlash.group(3)!);
              year = yRaw < 100 ? 2000 + yRaw : yRaw;
              fallbackYear = year;
            }
            parsedDate =
                '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
            remainder = mSlash.group(4) ?? '';
          }
        }
      }

      if (parsedDate != null) {
        flushEntry();
        currentDateIso = parsedDate;
        final matches = amountRegex.allMatches(remainder).toList();
        if (matches.isNotEmpty) {
          final String textPart =
              remainder.substring(0, matches.first.start).trim();
          if (textPart.isNotEmpty) currentDescBuffer.write(textPart);
          for (final m in matches) {
            final cleanNum =
                m.group(1)!.replaceAll('\$', '').replaceAll(',', '');
            final val = double.tryParse(cleanNum);
            if (val != null) currentAmounts.add(val);
          }
        } else {
          currentDescBuffer.write(remainder);
        }
      } else if (currentDateIso != null) {
        final matches = amountRegex.allMatches(line).toList();
        if (matches.isNotEmpty) {
          final String textPart = line.substring(0, matches.first.start).trim();
          if (textPart.isNotEmpty) {
            currentDescBuffer.write(' $textPart');
          }
          for (final m in matches) {
            final cleanNum =
                m.group(1)!.replaceAll('\$', '').replaceAll(',', '');
            final val = double.tryParse(cleanNum);
            if (val != null) currentAmounts.add(val);
          }
        } else {
          if (line.contains('Bankwest, a division of') ||
              line.contains('Make sure you check the entries')) {
            flushEntry();
          } else {
            currentDescBuffer.write(' $line');
          }
        }
      }
    }

    flushEntry();
    return results;
  }

  String _inferDebitType(String upperDesc) {
    if (upperDesc.contains('IB TRANSFER TO') ||
        upperDesc.contains('TRANSFER TO SAVINGS') ||
        upperDesc.contains('TRANSFER TO INVEST')) {
      return 'transfer';
    }
    return 'expense';
  }

  String _inferCreditType(String upperDesc, String targetAccountId) {
    final acc = _getAccountById(targetAccountId);
    if ((acc.kind == 'savings' || acc.kind == 'investing') &&
        (upperDesc.contains('TRANSFER FROM') ||
            upperDesc.contains('IB TRANSFER'))) {
      return 'transfer';
    }
    return 'income';
  }

  String _inferTypeFromKeywords(String upperDesc, String targetAccountId) {
    if (upperDesc.contains('IB TRANSFER TO') ||
        upperDesc.contains('TRANSFER TO SAVINGS') ||
        upperDesc.contains('TRANSFER TO INVEST')) {
      return 'transfer';
    }
    if (upperDesc.contains('DIRECT CREDIT') ||
        upperDesc.contains('SALARY') ||
        upperDesc.contains('PAYROLL') ||
        upperDesc.contains('WAGES') ||
        upperDesc.contains('REFUND') ||
        upperDesc.contains('DIVIDEND') ||
        upperDesc.contains('INTEREST PAID') ||
        upperDesc.contains('DEPOSIT')) {
      return 'income';
    }
    if (upperDesc.contains('TRANSFER FROM')) {
      return _inferCreditType(upperDesc, targetAccountId);
    }
    return 'expense';
  }

  void _openStatementReviewSheet(
    List<ParsedStatementItem> items, {
    required String targetAccountId,
  }) {
    String batchCategoryId =
        _categories.isNotEmpty ? _categories.first.id : '';
    final String accountName = _getAccountById(targetAccountId).name;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final int unknownCount = items
                .where((i) => i.includeInImport && !i.matchedRule)
                .length;
            final int selectedCount =
                items.where((i) => i.includeInImport).length;
            final int batchCheckedCount =
                items.where((i) => i.selectedForBatch).length;

            return FractionallySizedBox(
              heightFactor: 0.94,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Review ($accountName)',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(ctx),
                            ),
                          ],
                        ),
                        Text(
                          'Found ${items.length} items • $unknownCount new • $selectedCount to import',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Batch Select: $batchCheckedCount ticked',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF38BDF8),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () => setModalState(() {
                                          for (final i in items) {
                                            i.selectedForBatch = true;
                                          }
                                        }),
                                        child: const Text(
                                          'Select All',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF93C5FD),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      InkWell(
                                        onTap: () => setModalState(() {
                                          for (final i in items) {
                                            i.selectedForBatch = false;
                                          }
                                        }),
                                        child: const Text(
                                          'Clear',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (batchCheckedCount > 0) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (_categories.isNotEmpty)
                                      SizedBox(
                                        width: 150,
                                        child: DropdownButtonFormField<String>(
                                          value: _categories.any(
                                                  (c) => c.id == batchCategoryId)
                                              ? batchCategoryId
                                              : _categories.first.id,
                                          isDense: true,
                                          dropdownColor:
                                              const Color(0xFF1E293B),
                                          decoration: InputDecoration(
                                            isDense: true,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 6,
                                            ),
                                            filled: true,
                                            fillColor: const Color(0xFF1E293B),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          items: _categories
                                              .map(
                                                (c) => DropdownMenuItem(
                                                  value: c.id,
                                                  child: Text(
                                                    c.name,
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                          onChanged: (val) {
                                            if (val != null) {
                                              setModalState(
                                                () => batchCategoryId = val,
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF3B82F6),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          for (final i in items) {
                                            if (i.selectedForBatch) {
                                              i.type = 'expense';
                                              i.categoryId = batchCategoryId;
                                              i.includeInImport = true;
                                            }
                                          }
                                        });
                                      },
                                      child: const Text(
                                        'Set Env',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0D9488),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          for (final i in items) {
                                            if (i.selectedForBatch) {
                                              i.type = 'transfer';
                                              i.toAccountId ??=
                                                  _defaultDestinationAccount(
                                                      targetAccountId);
                                              i.includeInImport = true;
                                            }
                                          }
                                        });
                                      },
                                      child: const Text(
                                        'Set Transfer',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF475569),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: () {
                                        setModalState(() {
                                          for (final i in items) {
                                            if (i.selectedForBatch) {
                                              i.includeInImport = false;
                                              i.rememberRule = false;
                                            }
                                          }
                                        });
                                      },
                                      child: const Text(
                                        'Skip',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: items.length,
                      itemBuilder: (listCtx, idx) {
                        final item = items[idx];
                        final bool isInc = item.type == 'income';
                        final bool isTransfer = item.type == 'transfer';

                        Color amtColor = const Color(0xFFEF4444);
                        String amtPrefix = '-';
                        if (isInc) {
                          amtColor = const Color(0xFF10B981);
                          amtPrefix = '+';
                        } else if (isTransfer) {
                          amtColor = const Color(0xFF38BDF8);
                          amtPrefix = '⇄ ';
                        }

                        final otherAccounts = _accounts
                            .where((a) => a.id != targetAccountId)
                            .toList();

                        return Opacity(
                          opacity: item.includeInImport ? 1.0 : 0.45,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: item.selectedForBatch
                                    ? const Color(0xFF38BDF8)
                                    : !item.includeInImport
                                        ? const Color(0xFF334155)
                                        : item.matchedRule
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFF59E0B),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: item.selectedForBatch,
                                      activeColor: const Color(0xFF38BDF8),
                                      onChanged: (val) => setModalState(
                                        () => item.selectedForBatch =
                                            val ?? false,
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                item.date,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF94A3B8),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: item.matchedRule
                                                      ? const Color(0xFF064E3B)
                                                      : const Color(0xFF78350F),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  item.matchedRule
                                                      ? 'Auto-Matched'
                                                      : 'New — Explain Once',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: item.matchedRule
                                                        ? const Color(
                                                            0xFF34D399,
                                                          )
                                                        : const Color(
                                                            0xFFFBBF24,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item.rawDescription,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFFCBD5E1),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '$amtPrefix${_formatCurrency(item.amount)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: amtColor,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => setModalState(() {
                                            item.includeInImport =
                                                !item.includeInImport;
                                            item.rememberRule =
                                                item.includeInImport
                                                    ? !item.matchedRule
                                                    : false;
                                          }),
                                          child: Text(
                                            item.includeInImport
                                                ? 'Included (Skip)'
                                                : 'Skipped (Include)',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: item.includeInImport
                                                  ? const Color(0xFF94A3B8)
                                                  : const Color(0xFFFBBF24),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (item.includeInImport) ...[
                                  const Divider(color: Color(0xFF334155)),
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: TextFormField(
                                          initialValue: item.cleanName,
                                          onChanged: (val) =>
                                              item.cleanName = val.trim(),
                                          style: const TextStyle(fontSize: 13),
                                          decoration: InputDecoration(
                                            labelText: 'What was this for?',
                                            isDense: true,
                                            filled: true,
                                            fillColor: const Color(0xFF0F172A),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        flex: 2,
                                        child: DropdownButtonFormField<String>(
                                          value: item.type,
                                          isDense: true,
                                          dropdownColor:
                                              const Color(0xFF1E293B),
                                          decoration: InputDecoration(
                                            labelText: 'Type',
                                            isDense: true,
                                            filled: true,
                                            fillColor: const Color(0xFF0F172A),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          items: const [
                                            DropdownMenuItem(
                                              value: 'expense',
                                              child: Text(
                                                'Expense',
                                                style: TextStyle(fontSize: 13),
                                              ),
                                            ),
                                            DropdownMenuItem(
                                              value: 'income',
                                              child: Text(
                                                'Income',
                                                style: TextStyle(fontSize: 13),
                                              ),
                                            ),
                                            DropdownMenuItem(
                                              value: 'transfer',
                                              child: Text(
                                                'Transfer',
                                                style: TextStyle(fontSize: 13),
                                              ),
                                            ),
                                          ],
                                          onChanged: (val) {
                                            if (val != null) {
                                              setModalState(() {
                                                item.type = val;
                                                if (val == 'expense' &&
                                                    item.categoryId == null &&
                                                    _categories.isNotEmpty) {
                                                  item.categoryId =
                                                      _categories.first.id;
                                                }
                                                if (val == 'transfer' &&
                                                    item.toAccountId == null) {
                                                  item.toAccountId =
                                                      _defaultDestinationAccount(
                                                          targetAccountId);
                                                }
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (item.type == 'expense' &&
                                      _categories.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: _categories.any(
                                              (c) => c.id == item.categoryId)
                                          ? item.categoryId
                                          : _categories.first.id,
                                      isExpanded: true,
                                      isDense: true,
                                      dropdownColor: const Color(0xFF1E293B),
                                      decoration: InputDecoration(
                                        labelText: 'Budget Envelope',
                                        isDense: true,
                                        filled: true,
                                        fillColor: const Color(0xFF0F172A),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      items: _categories.map((c) {
                                        return DropdownMenuItem<String>(
                                          value: c.id,
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(
                                                  color: Color(c.colorValue),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                c.name,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(
                                            () => item.categoryId = val,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                  if (item.type == 'transfer' &&
                                      otherAccounts.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<String>(
                                      value: otherAccounts.any(
                                              (a) => a.id == item.toAccountId)
                                          ? item.toAccountId
                                          : otherAccounts.first.id,
                                      isExpanded: true,
                                      isDense: true,
                                      dropdownColor: const Color(0xFF1E293B),
                                      decoration: InputDecoration(
                                        labelText: 'Destination Account',
                                        isDense: true,
                                        filled: true,
                                        fillColor: const Color(0xFF0F172A),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      items: otherAccounts.map((a) {
                                        return DropdownMenuItem<String>(
                                          value: a.id,
                                          child: Text(
                                            a.name,
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(
                                            () => item.toAccountId = val,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      SizedBox(
                                        height: 28,
                                        width: 28,
                                        child: Checkbox(
                                          value: item.rememberRule,
                                          activeColor: const Color(0xFF10B981),
                                          onChanged: (val) => setModalState(
                                            () => item.rememberRule =
                                                val ?? false,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Remember "${item.ruleKeyword}" for future statements',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else if (!item.matchedRule &&
                                    item.ruleKeyword.isNotEmpty) ...[
                                  const Divider(color: Color(0xFF334155)),
                                  Row(
                                    children: [
                                      SizedBox(
                                        height: 28,
                                        width: 28,
                                        child: Checkbox(
                                          value: item.rememberRule,
                                          activeColor: const Color(0xFFFBBF24),
                                          onChanged: (val) => setModalState(
                                            () => item.rememberRule =
                                                val ?? false,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Always auto-skip "${item.ruleKeyword}"',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E293B),
                      border: Border(top: BorderSide(color: Color(0xFF334155))),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          final toImport = items
                              .where((i) => i.includeInImport)
                              .toList();
                          final skippedWithRule = items
                              .where((i) =>
                                  !i.includeInImport &&
                                  i.rememberRule &&
                                  i.ruleKeyword.isNotEmpty)
                              .toList();

                          final int nowMs =
                              DateTime.now().millisecondsSinceEpoch;
                          int rulesLearned = 0;

                          setState(() {
                            for (int idx = 0; idx < toImport.length; idx++) {
                              final item = toImport[idx];
                              final String noteTitle = item.cleanName.isNotEmpty
                                  ? item.cleanName
                                  : item.rawDescription;

                              _transactions.add(
                                BudgetTransaction(
                                  id: 'tx_${nowMs}_$idx',
                                  type: item.type,
                                  amount: item.amount,
                                  date: item.date,
                                  note: noteTitle,
                                  rawDescription: item.rawDescription,
                                  categoryId: item.type == 'expense'
                                      ? item.categoryId
                                      : null,
                                  accountId: targetAccountId,
                                  toAccountId: item.type == 'transfer'
                                      ? (item.toAccountId ??
                                          _defaultDestinationAccount(
                                              targetAccountId))
                                      : null,
                                  createdAt: nowMs + idx,
                                ),
                              );

                              if (item.rememberRule &&
                                  item.ruleKeyword.isNotEmpty) {
                                final existingRuleIdx =
                                    _merchantRules.indexWhere(
                                  (r) => r.keyword == item.ruleKeyword,
                                );
                                final newRule = MerchantRule(
                                  id: 'rule_${nowMs}_$idx',
                                  keyword: item.ruleKeyword,
                                  cleanName: noteTitle,
                                  type: item.type,
                                  categoryId: item.type == 'expense'
                                      ? item.categoryId
                                      : null,
                                  toAccountId: item.type == 'transfer'
                                      ? item.toAccountId
                                      : null,
                                  ignoreTransfer: false,
                                );
                                if (existingRuleIdx != -1) {
                                  _merchantRules[existingRuleIdx] = newRule;
                                } else {
                                  _merchantRules.add(newRule);
                                  rulesLearned++;
                                }
                              }
                            }

                            for (int idx = 0;
                                idx < skippedWithRule.length;
                                idx++) {
                              final item = skippedWithRule[idx];
                              final existingRuleIdx =
                                  _merchantRules.indexWhere(
                                (r) => r.keyword == item.ruleKeyword,
                              );
                              final ignoreRule = MerchantRule(
                                id: 'rule_ign_${nowMs}_$idx',
                                keyword: item.ruleKeyword,
                                cleanName: 'Ignored Transfer',
                                type: item.type,
                                categoryId: null,
                                ignoreTransfer: true,
                              );
                              if (existingRuleIdx != -1) {
                                _merchantRules[existingRuleIdx] = ignoreRule;
                              } else {
                                _merchantRules.add(ignoreRule);
                                rulesLearned++;
                              }
                            }

                            if (toImport.isNotEmpty) {
                              toImport.sort((a, b) => b.date.compareTo(a.date));
                              _activeYearMonth =
                                  _periodKeyForDate(toImport.first.date);
                            }
                          });

                          _saveData();
                          Navigator.pop(ctx);
                          _showSnack(
                            'Imported ${toImport.length} items to $accountName & saved $rulesLearned rule(s)!',
                          );
                        },
                        icon: const Icon(Icons.check_circle_outline),
                        label: Text(
                          'Import $selectedCount Transactions & Save Rules',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ===========================================================================
  // RECURRING & MANUAL TRANSACTION MODALS (WITH TRANSFER & ACCOUNT SUPPORT)
  // ===========================================================================

  void _applyRecurringToMonth() {
    if (_recurring.isEmpty) {
      _showSnack(
        'No recurring templates saved yet. Check "Save as monthly recurring template" when adding an item.',
      );
      return;
    }

    final (periodStart, _) = _getActivePeriodRange();
    final String dateStr = _isoDate(periodStart);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Load Recurring Items'),
        content: Text(
          'Add ${_recurring.length} recurring transaction(s) starting $dateStr for ${_formatActivePeriodLabel()}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              final int nowMs = DateTime.now().millisecondsSinceEpoch;
              setState(() {
                for (int i = 0; i < _recurring.length; i++) {
                  final r = _recurring[i];
                  _transactions.add(
                    BudgetTransaction(
                      id: 'tx_${nowMs}_$i',
                      type: r.type,
                      amount: r.amount,
                      date: dateStr,
                      note: r.note,
                      categoryId: r.categoryId,
                      accountId: r.accountId,
                      toAccountId: r.toAccountId,
                      createdAt: nowMs + i,
                    ),
                  );
                }
              });
              _saveData();
              _showSnack('Recurring transactions added!');
            },
            child: const Text('Load Items'),
          ),
        ],
      ),
    );
  }

  void _openTransactionModal({
    BudgetTransaction? existingTx,
    String? preselectedCategoryId,
  }) {
    final bool isEditing = existingTx != null;
    String txType = existingTx?.type ?? 'expense';
    final TextEditingController amountCtrl = TextEditingController(
      text: existingTx != null ? existingTx.amount.toStringAsFixed(2) : '',
    );
    final TextEditingController noteCtrl = TextEditingController(
      text: existingTx?.note ?? '',
    );

    final (periodStart, periodEnd) = _getActivePeriodRange();
    final String today = _todayString();
    final DateTime nowDay = DateTime.now();
    final DateTime cleanNow = DateTime(nowDay.year, nowDay.month, nowDay.day);
    final bool todayInPeriod =
        !cleanNow.isBefore(periodStart) && !cleanNow.isAfter(periodEnd);

    String selectedDate =
        existingTx?.date ?? (todayInPeriod ? today : _isoDate(periodStart));

    String selectedAccountId = existingTx?.accountId ??
        (_selectedAccountFilter != 'all'
            ? _selectedAccountFilter
            : (_accounts.isNotEmpty ? _accounts.first.id : 'acc_card'));
    if (!_accounts.any((a) => a.id == selectedAccountId) &&
        _accounts.isNotEmpty) {
      selectedAccountId = _accounts.first.id;
    }

    String selectedToAccountId = existingTx?.toAccountId ??
        _defaultDestinationAccount(selectedAccountId) ??
        selectedAccountId;

    String selectedCategoryId = preselectedCategoryId ??
        existingTx?.categoryId ??
        (_categories.isNotEmpty ? _categories.first.id : '');
    if (!_categories.any((c) => c.id == selectedCategoryId) &&
        _categories.isNotEmpty) {
      selectedCategoryId = _categories.first.id;
    }

    bool saveAsRecurring = false;
    bool rememberRuleForFuture =
        existingTx != null && existingTx.rawDescription.isNotEmpty;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final destAccounts =
                _accounts.where((a) => a.id != selectedAccountId).toList();
            if (destAccounts.isNotEmpty &&
                !destAccounts.any((a) => a.id == selectedToAccountId)) {
              selectedToAccountId = destAccounts.first.id;
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Edit Transaction' : 'New Transaction',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    if (existingTx != null &&
                        existingTx.rawDescription.isNotEmpty) ...[
                      Text(
                        'Bank text: ${existingTx.rawDescription}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => txType = 'expense'),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: txType == 'expense'
                                      ? const Color(0xFFEF4444)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Expense',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: txType == 'expense'
                                        ? Colors.white
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => txType = 'income'),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: txType == 'income'
                                      ? const Color(0xFF10B981)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Income',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: txType == 'income'
                                        ? Colors.white
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setModalState(() => txType = 'transfer'),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: txType == 'transfer'
                                      ? const Color(0xFF0284C7)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Transfer',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: txType == 'transfer'
                                        ? Colors.white
                                        : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: amountCtrl,
                            autofocus: !isEditing,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: 'Amount (\$)',
                              prefixText: '\$ ',
                              filled: true,
                              fillColor: const Color(0xFF0F172A),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final DateTime initial =
                                  DateTime.tryParse(selectedDate) ??
                                      DateTime.now();
                              final DateTime? picked = await showDatePicker(
                                context: modalCtx,
                                initialDate: initial,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                setModalState(() {
                                  selectedDate = _isoDate(picked);
                                });
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: 'Date',
                                filled: true,
                                fillColor: const Color(0xFF0F172A),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(selectedDate),
                                  const Icon(Icons.calendar_today, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_accounts.isNotEmpty) ...[
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: txType == 'transfer'
                              ? 'From Account'
                              : 'Account',
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedAccountId,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF1E293B),
                            items: _accounts.map((a) {
                              return DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(a.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedAccountId = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (txType == 'transfer' && destAccounts.isNotEmpty) ...[
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'To Account (Savings / Investing)',
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedToAccountId,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF1E293B),
                            items: destAccounts.map((a) {
                              return DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(a.name),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedToAccountId = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (txType == 'expense' && _categories.isNotEmpty) ...[
                      InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Category Envelope',
                          filled: true,
                          fillColor: const Color(0xFF0F172A),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategoryId,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF1E293B),
                            items: _categories.map((c) {
                              return DropdownMenuItem<String>(
                                value: c.id,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Color(c.colorValue),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(c.name),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedCategoryId = val);
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      controller: noteCtrl,
                      decoration: InputDecoration(
                        labelText: 'Description / Note',
                        hintText: txType == 'transfer'
                            ? 'e.g., Weekly savings transfer'
                            : 'e.g., Weekly groceries, Fuel, Paycheck',
                        filled: true,
                        fillColor: const Color(0xFF0F172A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!isEditing)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: saveAsRecurring,
                        activeColor: const Color(0xFF3B82F6),
                        title: const Text(
                          'Save as monthly recurring template',
                          style: TextStyle(fontSize: 14),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (val) {
                          setModalState(() => saveAsRecurring = val ?? false);
                        },
                      ),
                    if (isEditing && existingTx.rawDescription.isNotEmpty)
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: rememberRuleForFuture,
                        activeColor: const Color(0xFF10B981),
                        title: const Text(
                          'Update smart rule for future statements',
                          style: TextStyle(fontSize: 14),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (val) {
                          setModalState(
                            () => rememberRuleForFuture = val ?? false,
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        final double? amount =
                            double.tryParse(amountCtrl.text.trim());
                        final String note = noteCtrl.text.trim();
                        if (amount == null || amount <= 0) {
                          _showSnack('Please enter a valid amount.');
                          return;
                        }
                        if (note.isEmpty) {
                          _showSnack('Please enter a description.');
                          return;
                        }

                        final int nowMs = DateTime.now().millisecondsSinceEpoch;
                        setState(() {
                          if (existingTx != null) {
                            final idx = _transactions
                                .indexWhere((t) => t.id == existingTx.id);
                            if (idx != -1) {
                              _transactions[idx] = BudgetTransaction(
                                id: existingTx.id,
                                type: txType,
                                amount: amount,
                                date: selectedDate,
                                note: note,
                                rawDescription: existingTx.rawDescription,
                                categoryId: txType == 'expense'
                                    ? selectedCategoryId
                                    : null,
                                accountId: selectedAccountId,
                                toAccountId: txType == 'transfer'
                                    ? selectedToAccountId
                                    : null,
                                createdAt: existingTx.createdAt,
                              );
                            }
                            if (rememberRuleForFuture &&
                                existingTx.rawDescription.isNotEmpty) {
                              final kw = _extractSuggestedKeyword(
                                existingTx.rawDescription,
                              );
                              final rIdx = _merchantRules
                                  .indexWhere((r) => r.keyword == kw);
                              final rule = MerchantRule(
                                id: 'rule_$nowMs',
                                keyword: kw,
                                cleanName: note,
                                type: txType,
                                categoryId: txType == 'expense'
                                    ? selectedCategoryId
                                    : null,
                                toAccountId: txType == 'transfer'
                                    ? selectedToAccountId
                                    : null,
                              );
                              if (rIdx != -1) {
                                _merchantRules[rIdx] = rule;
                              } else {
                                _merchantRules.add(rule);
                              }
                            }
                          } else {
                            _transactions.add(
                              BudgetTransaction(
                                id: 'tx_$nowMs',
                                type: txType,
                                amount: amount,
                                date: selectedDate,
                                note: note,
                                categoryId: txType == 'expense'
                                    ? selectedCategoryId
                                    : null,
                                accountId: selectedAccountId,
                                toAccountId: txType == 'transfer'
                                    ? selectedToAccountId
                                    : null,
                                createdAt: nowMs,
                              ),
                            );

                            if (saveAsRecurring) {
                              _recurring.add(
                                RecurringTemplate(
                                  id: 'rec_$nowMs',
                                  type: txType,
                                  amount: amount,
                                  note: note,
                                  categoryId: txType == 'expense'
                                      ? selectedCategoryId
                                      : null,
                                  accountId: selectedAccountId,
                                  toAccountId: txType == 'transfer'
                                      ? selectedToAccountId
                                      : null,
                                ),
                              );
                            }
                          }
                          _activeYearMonth = _periodKeyForDate(selectedDate);
                        });

                        _saveData();
                        Navigator.pop(ctx);
                        _showSnack(
                          isEditing
                              ? 'Transaction updated!'
                              : 'Transaction saved!',
                        );
                      },
                      child: Text(
                        isEditing ? 'Update Transaction' : 'Save Transaction',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteTransaction(BudgetTransaction tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Delete Transaction'),
        content: Text('Delete "${tx.note}" (${_formatCurrency(tx.amount)})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _transactions.removeWhere((t) => t.id == tx.id);
              });
              _saveData();
              _showSnack('Transaction deleted.');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 1: DASHBOARD, ACCOUNT TABS, DONUT PIE CHART & ENVELOPES
  // ===========================================================================

  Widget _buildAccountFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All Accounts'),
            selected: _selectedAccountFilter == 'all',
            selectedColor: const Color(0xFF3B82F6),
            onSelected: (_) => setState(() {
              _selectedAccountFilter = 'all';
              _selectedPieSliceIndex = null;
            }),
          ),
          const SizedBox(width: 8),
          ..._accounts.map((acc) {
            final bool selected = _selectedAccountFilter == acc.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Color(acc.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                label: Text(acc.name),
                selected: selected,
                selectedColor: Color(acc.colorValue),
                onSelected: (_) => setState(() {
                  _selectedAccountFilter = acc.id;
                  _selectedPieSliceIndex = null;
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSpendingPieChartCard(
    List<BudgetTransaction> periodTxs,
    double totalSpent,
  ) {
    final Map<String, double> catTotals = {};
    for (final tx in periodTxs.where((t) => t.type == 'expense')) {
      final String cid = tx.categoryId ?? 'other';
      catTotals[cid] = (catTotals[cid] ?? 0.0) + tx.amount;
    }

    final List<PieSliceData> slices = [];
    catTotals.forEach((cid, amount) {
      if (amount <= 0) return;
      final cat = _getCategoryById(cid);
      slices.add(
        PieSliceData(
          id: cid,
          label: cat.name,
          amount: amount,
          color: Color(cat.colorValue),
        ),
      );
    });
    slices.sort((a, b) => b.amount.compareTo(a.amount));

    final int? safeIndex = (_selectedPieSliceIndex != null &&
            _selectedPieSliceIndex! >= 0 &&
            _selectedPieSliceIndex! < slices.length)
        ? _selectedPieSliceIndex
        : null;
    final PieSliceData? focusedSlice =
        safeIndex != null ? slices[safeIndex] : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Spending Breakdown',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (focusedSlice != null)
                GestureDetector(
                  onTap: () => setState(() => _selectedPieSliceIndex = null),
                  child: const Text(
                    'Reset',
                    style: TextStyle(fontSize: 12, color: Color(0xFF38BDF8)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (slices.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No expenses in this period to chart.',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                ),
              ),
            )
          else
            Row(
              children: [
                GestureDetector(
                  onTapUp: (details) {
                    const double chartSize = 156.0;
                    const Offset center =
                        Offset(chartSize / 2, chartSize / 2);
                    final Offset delta = details.localPosition - center;
                    final double dist = delta.distance;
                    if (dist < 36 || dist > 78) {
                      setState(() => _selectedPieSliceIndex = null);
                      return;
                    }
                    double angle = math.atan2(delta.dy, delta.dx) + math.pi / 2;
                    if (angle < 0) angle += 2 * math.pi;
                    double accum = 0.0;
                    for (int i = 0; i < slices.length; i++) {
                      final double sweep =
                          (slices[i].amount / totalSpent) * 2 * math.pi;
                      if (angle >= accum && angle < accum + sweep) {
                        setState(() {
                          _selectedPieSliceIndex =
                              (_selectedPieSliceIndex == i) ? null : i;
                        });
                        break;
                      }
                      accum += sweep;
                    }
                  },
                  child: SizedBox(
                    width: 156,
                    height: 156,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(156, 156),
                          painter: DonutChartPainter(
                            slices: slices,
                            selectedIndex: safeIndex,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              focusedSlice != null
                                  ? '${((focusedSlice.amount / totalSpent) * 100).round()}%'
                                  : 'TOTAL',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _formatCurrency(
                                focusedSlice != null
                                    ? focusedSlice.amount
                                    : totalSpent,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    children: List.generate(slices.length, (i) {
                      final slice = slices[i];
                      final int pct = totalSpent > 0
                          ? ((slice.amount / totalSpent) * 100).round()
                          : 0;
                      final bool isSel = safeIndex == i;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() {
                          _selectedPieSliceIndex = isSel ? null : i;
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: isSel
                                ? slice.color.withValues(alpha: 0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: slice.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  slice.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSel
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    final periodTxs = _getPeriodTransactions();
    final (periodStart, periodEnd) = _getActivePeriodRange();

    final double totalIncome = periodTxs
        .where((t) =>
            t.type == 'income' &&
            (_selectedAccountFilter == 'all' ||
                t.accountId == _selectedAccountFilter))
        .fold(0.0, (sum, t) => sum + t.amount);

    final double totalSpent = periodTxs
        .where((t) =>
            t.type == 'expense' &&
            (_selectedAccountFilter == 'all' ||
                t.accountId == _selectedAccountFilter))
        .fold(0.0, (sum, t) => sum + t.amount);

    // Net money moved into Savings & Investing accounts during this period
    final double savedAndInvested = periodTxs.where((t) {
      if (t.type != 'transfer') return false;
      final dest = _getAccountById(t.toAccountId);
      return dest.kind == 'savings' || dest.kind == 'investing';
    }).fold(0.0, (sum, t) => sum + t.amount);

    final Map<String, double> categoryRollovers = {};
    double totalBudgeted = 0.0;
    for (final cat in _categories) {
      final rollover = _getCategoryRollover(cat);
      categoryRollovers[cat.id] = rollover;
      totalBudgeted += cat.limit + rollover;
    }

    final double remainingBudget = totalBudgeted - totalSpent;
    final double netCashFlow = totalIncome - totalSpent;
    final double overallProgress = totalBudgeted > 0
        ? (totalSpent / totalBudgeted).clamp(0.0, 1.0)
        : 0.0;
    final int overallPct =
        totalBudgeted > 0 ? ((totalSpent / totalBudgeted) * 100).round() : 0;

    final nowDay = DateTime.now();
    final cleanToday = DateTime(nowDay.year, nowDay.month, nowDay.day);
    int daysLeft = 1;
    if (cleanToday.isBefore(periodStart)) {
      daysLeft = periodEnd.difference(periodStart).inDays + 1;
    } else if (!cleanToday.isAfter(periodEnd)) {
      daysLeft = periodEnd.difference(cleanToday).inDays + 1;
    }
    final double safeToSpendPerDay =
        remainingBudget > 0 ? remainingBudget / daysLeft : 0.0;

    Color overallBarColor = const Color(0xFF3B82F6);
    if (totalSpent > totalBudgeted) {
      overallBarColor = const Color(0xFFEF4444);
    } else if (overallPct >= 85) {
      overallBarColor = const Color(0xFFF59E0B);
    }

    final Map<String, double> merchantTotals = {};
    final Map<String, int> merchantCounts = {};
    for (final tx in periodTxs.where((t) => t.type == 'expense')) {
      final key = tx.note.trim().isEmpty ? 'Other' : tx.note.trim();
      merchantTotals[key] = (merchantTotals[key] ?? 0.0) + tx.amount;
      merchantCounts[key] = (merchantCounts[key] ?? 0) + 1;
    }
    final topMerchants = merchantTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final subscriptions = _detectSubscriptions();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        _buildAccountFilterBar(),
        const SizedBox(height: 12),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: _isParsingPdf ? null : _openAccountUploadPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isParsingPdf
                            ? 'Reading Bankwest PDF...'
                            : 'Upload Bankwest PDF Statement',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose Card, Savings, or Investing • ${_merchantRules.length} smart rules',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFDBEAFE),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.upload_file, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                label: 'PERIOD INCOME',
                value: _formatCurrency(totalIncome),
                valueColor: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildSummaryCard(
                label: 'PERIOD SPENT',
                value: _formatCurrency(totalSpent),
                valueColor: const Color(0xFFEF4444),
              ),
            ),
          ],
        ),
        if (savedAndInvested > 0) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF064E3B).withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.savings_outlined,
                        color: Color(0xFF34D399), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'TRANSFERRED TO SAVINGS / INVESTING',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFA7F3D0),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                Text(
                  '+${_formatCurrency(savedAndInvested)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF34D399),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REMAINING ENVELOPE BUDGET',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(remainingBudget),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: remainingBudget >= 0
                              ? Colors.white
                              : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'SAFE / DAY (${daysLeft}d LEFT)',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF94A3B8),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(safeToSpendPerDay),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: safeToSpendPerDay > 0
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFFEF4444),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: overallProgress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFF0F172A),
                  valueColor: AlwaysStoppedAnimation<Color>(overallBarColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Budget + Rollover: ${_formatCurrency(totalBudgeted)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  Text(
                    'Cash Net: ${netCashFlow >= 0 ? '+' : ''}${_formatCurrency(netCashFlow)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: netCashFlow >= 0
                          ? const Color(0xFF34D399)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildSpendingPieChartCard(periodTxs, totalSpent),
        if (topMerchants.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Where Your Money Went (Top Merchants)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              children: topMerchants.take(6).map((entry) {
                final int count = merchantCounts[entry.key] ?? 1;
                final double share =
                    totalSpent > 0 ? (entry.value / totalSpent) : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${entry.key} (${count}x)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${_formatCurrency(entry.value)} (${(share * 100).round()}%)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: share.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: const Color(0xFF0F172A),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        if (subscriptions.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(
            'Detected Subscriptions & Repeat Bills',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              children: subscriptions.map((sub) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.merchantName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              '${sub.cadence} • ${sub.occurrences}x seen (last ${sub.lastDate})',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '~${_formatCurrency(sub.averageAmount)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Category Envelopes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF334155),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
              onPressed: _applyRecurringToMonth,
              icon: const Icon(Icons.repeat, size: 16),
              label: const Text(
                'Load Recurring',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ..._categories.map((cat) {
          final double spent = periodTxs
              .where((t) =>
                  t.type == 'expense' &&
                  t.categoryId == cat.id &&
                  (_selectedAccountFilter == 'all' ||
                      t.accountId == _selectedAccountFilter))
              .fold(0.0, (sum, t) => sum + t.amount);
          final double rollover = categoryRollovers[cat.id] ?? 0.0;
          final double effectiveLimit = cat.limit + rollover;
          final double left = effectiveLimit - spent;
          final double rawRatio = effectiveLimit > 0
              ? (spent / effectiveLimit)
              : (spent > 0 ? 1.0 : 0.0);
          final double progress = rawRatio.clamp(0.0, 1.0);
          final int pct = (rawRatio * 100).round();

          final double prevSpend = _getPreviousMonthCategorySpend(cat.id);
          final double deltaVsPrev = spent - prevSpend;

          Color barColor = Color(cat.colorValue);
          if (spent > effectiveLimit) {
            barColor = const Color(0xFFEF4444);
          } else if (pct >= 85) {
            barColor = const Color(0xFFF59E0B);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () =>
                  _openTransactionModal(preselectedCategoryId: cat.id),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Color(cat.colorValue),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  cat.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (rollover > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF064E3B),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '+${_formatCurrency(rollover)} roll',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF34D399),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                            children: [
                              TextSpan(
                                text: _formatCurrency(spent),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                  text: ' / ${_formatCurrency(effectiveLimit)}'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFF0F172A),
                        valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          left >= 0
                              ? '${_formatCurrency(left)} left'
                              : '${_formatCurrency(left.abs())} over budget',
                          style: TextStyle(
                            fontSize: 12,
                            color: left >= 0
                                ? const Color(0xFF94A3B8)
                                : const Color(0xFFEF4444),
                          ),
                        ),
                        Text(
                          prevSpend > 0
                              ? 'vs last: ${deltaVsPrev >= 0 ? '+' : ''}${_formatCurrency(deltaVsPrev)}'
                              : (effectiveLimit > 0 ? '$pct%' : '-'),
                          style: TextStyle(
                            fontSize: 12,
                            color: prevSpend > 0 && deltaVsPrev > 0
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF94A3B8),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 2: HISTORY (WITH BULK TRANSFER / ACCOUNT REASSIGNMENT)
  // ===========================================================================

  Widget _buildTransactionsTab() {
    final periodTxs = _getPeriodTransactions();
    final filtered = periodTxs.where((t) {
      if (_filterType != 'all' && t.type != _filterType) return false;
      if (_searchQuery.isEmpty) return true;
      final String q = _searchQuery.toLowerCase();
      final String catName = t.type == 'income'
          ? 'income'
          : t.type == 'transfer'
              ? 'transfer'
              : _getCategoryById(t.categoryId).name.toLowerCase();
      final String accName = _getAccountById(t.accountId).name.toLowerCase();
      return t.note.toLowerCase().contains(q) ||
          t.rawDescription.toLowerCase().contains(q) ||
          catName.contains(q) ||
          accName.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              _buildAccountFilterBar(),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search notes, bank text, account, or category...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF1E293B),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF334155)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All', 'all'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Expenses', 'expense'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Income', 'income'),
                    const SizedBox(width: 8),
                    _buildFilterChip('Transfers', 'transfer'),
                  ],
                ),
              ),
              if (_selectedHistoryIds.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF38BDF8)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_selectedHistoryIds.length} selected',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF38BDF8),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final destId =
                              _defaultDestinationAccount('acc_card') ??
                                  'acc_savings';
                          setState(() {
                            for (final tx in _transactions) {
                              if (_selectedHistoryIds.contains(tx.id)) {
                                tx.type = 'transfer';
                                tx.categoryId = null;
                                tx.toAccountId = destId;
                              }
                            }
                            _selectedHistoryIds.clear();
                          });
                          _saveData();
                          _showSnack('Converted selected items to Transfers!');
                        },
                        child: const Text(
                          'Mark as Transfer',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _selectedHistoryIds.clear()),
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    'No transactions in ${_formatActivePeriodLabel()}.',
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, idx) {
                    final tx = filtered[idx];
                    final bool isIncome = tx.type == 'income';
                    final bool isTransfer = tx.type == 'transfer';
                    final BudgetAccount srcAcc = _getAccountById(tx.accountId);
                    final BudgetAccount? dstAcc = tx.toAccountId != null
                        ? _getAccountById(tx.toAccountId)
                        : null;

                    int badgeColorVal = 0xFF64748B;
                    String badgeText = 'Other';
                    if (isIncome) {
                      badgeColorVal = 0xFF10B981;
                      badgeText = 'Income';
                    } else if (isTransfer) {
                      badgeColorVal = 0xFF0284C7;
                      badgeText = '→ ${dstAcc?.name ?? 'Savings'}';
                    } else {
                      final cat = _getCategoryById(tx.categoryId);
                      badgeColorVal = cat.colorValue;
                      badgeText = cat.name;
                    }

                    Color amtColor = const Color(0xFFEF4444);
                    String amtPrefix = '-';
                    if (isIncome) {
                      amtColor = const Color(0xFF10B981);
                      amtPrefix = '+';
                    } else if (isTransfer) {
                      amtColor = const Color(0xFF38BDF8);
                      amtPrefix = '⇄ ';
                    }

                    final bool isChecked =
                        _selectedHistoryIds.contains(tx.id);

                    return InkWell(
                      onLongPress: () {
                        setState(() {
                          if (isChecked) {
                            _selectedHistoryIds.remove(tx.id);
                          } else {
                            _selectedHistoryIds.add(tx.id);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isChecked
                                ? const Color(0xFF38BDF8)
                                : const Color(0xFF334155),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Color(badgeColorVal),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.note,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (tx.rawDescription.isNotEmpty &&
                                      tx.rawDescription.toLowerCase() !=
                                          tx.note.toLowerCase()) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      tx.rawDescription,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        tx.date,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Color(srcAcc.colorValue)
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          srcAcc.name,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(srcAcc.colorValue),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF334155),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          badgeText,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$amtPrefix${_formatCurrency(tx.amount)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: amtColor,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit_outlined, size: 19),
                              onPressed: () =>
                                  _openTransactionModal(existingTx: tx),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 19,
                                color: Color(0xFFEF4444),
                              ),
                              onPressed: () => _confirmDeleteTransaction(tx),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final bool selected = _filterType == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFF3B82F6),
      onSelected: (_) => setState(() => _filterType = value),
    );
  }

  // ===========================================================================
  // TAB 3: BUDGETS & ROLLOVER SETTINGS
  // ===========================================================================

  Widget _buildCategoriesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Budget Period Mode',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Calendar Month'),
                      selected: _periodMode == 'calendar',
                      selectedColor: const Color(0xFF3B82F6),
                      onSelected: (_) {
                        setState(() {
                          _periodMode = 'calendar';
                          _alignActiveMonthToToday();
                        });
                        _saveData();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: Text('Pay Cycle (from day $_payCycleStartDay)'),
                      selected: _periodMode == 'paycycle',
                      selectedColor: const Color(0xFF3B82F6),
                      onSelected: (_) {
                        setState(() {
                          _periodMode = 'paycycle';
                          _alignActiveMonthToToday();
                        });
                        _saveData();
                      },
                    ),
                  ),
                ],
              ),
              if (_periodMode == 'paycycle') ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Cycle Start Day (1–28):',
                      style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                    ),
                    Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            setState(() {
                              _payCycleStartDay =
                                  (_payCycleStartDay - 1).clamp(1, 28);
                              _alignActiveMonthToToday();
                            });
                            _saveData();
                          },
                        ),
                        Text(
                          'Day $_payCycleStartDay',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            setState(() {
                              _payCycleStartDay =
                                  (_payCycleStartDay + 1).clamp(1, 28);
                              _alignActiveMonthToToday();
                            });
                            _saveData();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _editingCategoryId == null
                    ? 'Add Category Envelope'
                    : 'Edit Category Envelope',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catNameController,
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  hintText: 'e.g., Groceries',
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _catLimitController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Monthly Target (\$)',
                  prefixText: '\$ ',
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _selectedCatRollover,
                activeColor: const Color(0xFF10B981),
                title: const Text(
                  'Roll over unspent balance from prior months',
                  style: TextStyle(fontSize: 13),
                ),
                onChanged: (val) =>
                    setState(() => _selectedCatRollover = val),
              ),
              const SizedBox(height: 8),
              const Text(
                'Envelope Color',
                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: paletteColors.map((colorVal) {
                  final bool isSelected = _selectedCatColor == colorVal;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCatColor = colorVal),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(colorVal),
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _saveCategoryFromForm,
                      child: Text(
                        _editingCategoryId == null
                            ? 'Save Category'
                            : 'Update Category',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (_editingCategoryId != null) ...[
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: _resetCategoryForm,
                      child: const Text('Cancel'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Active Categories',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ..._categories.map((cat) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Color(cat.colorValue),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Target: ${_formatCurrency(cat.limit)}${cat.rolloverEnabled ? ' • Rollover ON' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () {
                    setState(() {
                      _editingCategoryId = cat.id;
                      _catNameController.text = cat.name;
                      _catLimitController.text = cat.limit.toStringAsFixed(2);
                      _selectedCatColor = cat.colorValue;
                      _selectedCatRollover = cat.rolloverEnabled;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Color(0xFFEF4444),
                  ),
                  onPressed: () => _deleteCategory(cat),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  void _saveCategoryFromForm() {
    final String name = _catNameController.text.trim();
    final double limit =
        double.tryParse(_catLimitController.text.trim()) ?? 0.0;
    if (name.isEmpty) {
      _showSnack('Please enter a category name.');
      return;
    }

    setState(() {
      if (_editingCategoryId != null) {
        final idx = _categories.indexWhere((c) => c.id == _editingCategoryId);
        if (idx != -1) {
          _categories[idx] = BudgetCategory(
            id: _editingCategoryId!,
            name: name,
            limit: limit,
            colorValue: _selectedCatColor,
            rolloverEnabled: _selectedCatRollover,
          );
        }
      } else {
        _categories.add(
          BudgetCategory(
            id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            limit: limit,
            colorValue: _selectedCatColor,
            rolloverEnabled: _selectedCatRollover,
          ),
        );
      }
    });
    _resetCategoryForm();
    _saveData();
    _showSnack('Category saved!');
  }

  void _resetCategoryForm() {
    setState(() {
      _editingCategoryId = null;
      _catNameController.clear();
      _catLimitController.clear();
      _selectedCatColor = paletteColors[0];
      _selectedCatRollover = false;
    });
  }

  void _deleteCategory(BudgetCategory cat) {
    if (_categories.length <= 1) {
      _showSnack('You must keep at least one category.');
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Delete Category'),
        content: Text('Delete "${cat.name}"? Existing transactions stay safe.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() => _categories.removeWhere((c) => c.id == cat.id));
              _saveData();
              _showSnack('Category deleted.');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 4: DATA, SMART RULES, BACKUPS & RESTORE
  // ===========================================================================

  Future<void> _pickAndRestoreJsonFile() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final Uint8List? bytes = result.files.first.bytes;
      if (bytes == null || bytes.isEmpty) {
        _showSnack('Could not read JSON file bytes.');
        return;
      }

      _applyRestoredJson(utf8.decode(bytes));
    } catch (e) {
      _showSnack('Restore failed: $e');
    }
  }

  void _applyRestoredJson(String rawJson) {
    try {
      final Map<String, dynamic> parsed = jsonDecode(rawJson.trim());
      final List<dynamic> accList = parsed['accounts'] ?? [];
      final List<dynamic> catList = parsed['categories'] ?? [];
      final List<dynamic> txList = parsed['transactions'] ?? [];
      final List<dynamic> recList = parsed['recurring'] ?? [];
      final List<dynamic> ruleList = parsed['merchantRules'] ?? [];

      setState(() {
        _accounts = accList
            .map((e) => BudgetAccount.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (_accounts.isEmpty) {
          _accounts = _getDefaultAccounts();
        }
        _categories = catList
            .map((e) => BudgetCategory.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _transactions = txList
            .map((e) =>
                BudgetTransaction.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _recurring = recList
            .map((e) =>
                RecurringTemplate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _merchantRules = ruleList
            .map((e) => MerchantRule.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (_categories.isEmpty) {
          _categories = _getDefaultCategories();
        }
        _periodMode =
            parsed['periodMode']?.toString() == 'paycycle'
                ? 'paycycle'
                : 'calendar';
        _payCycleStartDay =
            ((parsed['payCycleStartDay'] as num?)?.toInt() ?? 15).clamp(1, 28);
        _alignActiveMonthToToday();
      });
      _saveData();
      _showSnack('Backup & smart rules restored!');
    } catch (e) {
      _showSnack('Invalid JSON backup format.');
    }
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Smart Merchant Memory (${_merchantRules.length} Rules)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Keywords you have taught PocketLedger. When a Bankwest PDF contains these words, it auto-names, categorizes, marks as transfer, or skips them.',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 12),
              if (_merchantRules.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No rules learned yet. Upload a Bankwest PDF statement on the Dashboard to teach the app!',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  ),
                )
              else
                ..._merchantRules.map((rule) {
                  final bool isInc = rule.type == 'income';
                  final bool isTrf = rule.type == 'transfer';
                  final String statusText = rule.ignoreTransfer
                      ? 'Auto-Skip Transfer'
                      : isTrf
                          ? 'Transfer → ${_getAccountById(rule.toAccountId).name}'
                          : 'Category: ${isInc ? 'Income' : _getCategoryById(rule.categoryId).name}';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '"${rule.keyword}" → ${rule.cleanName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      statusText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                      ),
                      onPressed: () {
                        setState(() => _merchantRules
                            .removeWhere((item) => item.id == rule.id));
                        _saveData();
                      },
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Backup & Spreadsheet Export',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Copy a JSON backup or CSV export to your clipboard, or pick a JSON backup file to restore.',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _copyJsonBackup,
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copy Full JSON Backup to Clipboard'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _copyCsvExport,
                icon: const Icon(Icons.table_chart_outlined, size: 18),
                label: const Text('Copy All Transactions as CSV'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF334155)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _pickAndRestoreJsonFile,
                icon: const Icon(Icons.folder_open, size: 18),
                label: const Text('Restore from JSON Backup File'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _openRestoreJsonDialog,
                icon: const Icon(Icons.paste, size: 16),
                label: const Text(
                  'Paste JSON Backup Instead',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Recurring Monthly Templates (${_recurring.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Load these into any period with one tap on the Dashboard.',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 12),
              if (_recurring.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No recurring templates saved yet.',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              else
                ..._recurring.map((r) {
                  final bool isInc = r.type == 'income';
                  final bool isTrf = r.type == 'transfer';
                  final String catName = isInc
                      ? 'Income'
                      : isTrf
                          ? 'Transfer → ${_getAccountById(r.toAccountId).name}'
                          : _getCategoryById(r.categoryId).name;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      r.note,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '$catName • ${_getAccountById(r.accountId).name}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatCurrency(r.amount),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isInc
                                ? const Color(0xFF10B981)
                                : isTrf
                                    ? const Color(0xFF38BDF8)
                                    : const Color(0xFFEF4444),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFEF4444),
                          ),
                          onPressed: () {
                            setState(() => _recurring
                                .removeWhere((item) => item.id == r.id));
                            _saveData();
                          },
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEF4444)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Danger Zone',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Permanently erase all transactions, rules, and reset categories to defaults.',
                style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                ),
                onPressed: _confirmFactoryReset,
                child: const Text('Factory Reset All Data'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _buildFullBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'accounts': _accounts.map((e) => e.toJson()).toList(),
      'categories': _categories.map((e) => e.toJson()).toList(),
      'transactions': _transactions.map((e) => e.toJson()).toList(),
      'recurring': _recurring.map((e) => e.toJson()).toList(),
      'merchantRules': _merchantRules.map((e) => e.toJson()).toList(),
      'periodMode': _periodMode,
      'payCycleStartDay': _payCycleStartDay,
    });
  }

  String _buildCsvString() {
    final List<String> rows = [
      'Date,Account,Type,CategoryOrDestination,Description,BankText,Amount'
    ];
    final sorted = List<BudgetTransaction>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    for (final t in sorted) {
      final String accName = _getAccountById(t.accountId).name;
      final String catName = t.type == 'income'
          ? 'Income'
          : t.type == 'transfer'
              ? 'To ${_getAccountById(t.toAccountId).name}'
              : _getCategoryById(t.categoryId).name;
      final String safeAcc = '"${accName.replaceAll('"', '""')}"';
      final String safeCat = '"${catName.replaceAll('"', '""')}"';
      final String safeNote = '"${t.note.replaceAll('"', '""')}"';
      final String safeRaw = '"${t.rawDescription.replaceAll('"', '""')}"';
      final String signedAmt = t.type == 'expense'
          ? (-t.amount).toStringAsFixed(2)
          : t.amount.toStringAsFixed(2);
      rows.add(
          '${t.date},$safeAcc,${t.type},$safeCat,$safeNote,$safeRaw,$signedAmt');
    }
    return rows.join('\n');
  }

  void _copyJsonBackup() {
    Clipboard.setData(ClipboardData(text: _buildFullBackupJson()));
    _showSnack('JSON backup (including accounts & rules) copied to clipboard!');
  }

  void _copyCsvExport() {
    Clipboard.setData(ClipboardData(text: _buildCsvString()));
    _showSnack('CSV transactions copied to clipboard!');
  }

  void _openRestoreJsonDialog() {
    final TextEditingController jsonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Restore JSON Backup'),
        content: TextField(
          controller: jsonCtrl,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Paste your PocketLedger JSON backup here...',
            filled: true,
            fillColor: const Color(0xFF0F172A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _applyRestoredJson(jsonCtrl.text);
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  void _confirmFactoryReset() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Factory Reset All Data?'),
        content: const Text(
          'This will permanently delete all transactions, learned merchant rules, and restore default budget categories.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _accounts = _getDefaultAccounts();
                _categories = _getDefaultCategories();
                _transactions = [];
                _recurring = [];
                _merchantRules = [];
                _periodMode = 'calendar';
                _payCycleStartDay = 15;
                _selectedAccountFilter = 'all';
                _alignActiveMonthToToday();
              });
              _saveData();
              _showSnack('All data reset to defaults.');
            },
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        title: const Text(
          'PocketLedger',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: () => _shiftMonth(-1),
                ),
                Text(
                  _formatActivePeriodLabel(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTabIndex,
        children: [
          _buildDashboardTab(),
          _buildTransactionsTab(),
          _buildCategoriesTab(),
          _buildSettingsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        onPressed: () => _openTransactionModal(),
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0F172A),
        indicatorColor: const Color(0xFF1E293B),
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (idx) => setState(() => _currentTabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: Color(0xFF3B82F6)),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: Color(0xFF3B82F6)),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart, color: Color(0xFF3B82F6)),
            label: 'Budgets',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: Color(0xFF3B82F6)),
            label: 'Data',
          ),
        ],
      ),
    );
  }
}
