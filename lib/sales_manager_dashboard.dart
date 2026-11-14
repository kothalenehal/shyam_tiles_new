import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'model/user.dart';
import 'profile.dart';
import 'common/api_constant.dart';
import 'common/request.dart';
import 'model/owner_dashboard_data.dart';
import 'model/visitor.dart';

class SalesManagerDashboardScreen extends StatefulWidget {
  const SalesManagerDashboardScreen({super.key});

  @override
  State<SalesManagerDashboardScreen> createState() =>
      _SalesManagerDashboardScreenState();
}

class _SalesManagerDashboardScreenState
    extends State<SalesManagerDashboardScreen> {
  int _selectedIndex = 0;
  DashboardFilter _currentFilter = DashboardFilter.thisMonth();
  late String _selectedLocation;

  String _salesmanSearchQuery = '';
  String _salesmanFilterType =
      'All'; // 'All', 'Top (>=80%)', 'Attention (<80%)'

  String _invoiceSearchQuery = '';
  String _invoiceStatusFilter = 'All'; // 'All', 'Outstanding'
  List<_ManagerSalesman> _liveSalesmen = <_ManagerSalesman>[];
  List<_ManagerInvoice> _liveInvoices = <_ManagerInvoice>[];
  bool _managerInvoicesLoaded = false;
  bool _loadingSalesmen = false;

  List<VisitorItem> _notConvertedLeads = [];
  bool _isLoadingLeads = false;

  // Master datasets per period
  static final Map<DashboardPeriodType, _ManagerPeriodData> _periodData = {
    DashboardPeriodType.today: const _ManagerPeriodData(
      actualSales: '₹78,500',
      achievement: '76%',
      remaining: '24%',
      bills: '5',
      orders: '4',
      avgOrder: '₹19,625',
      discount: '4.2%',
      visits: '11',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹32,000', '85%', '2',
            '₹38,000', '₹6,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹24,500', '80%', '1',
            '₹30,000', '₹5,500'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹14,000', '70%', '1',
            '₹20,000', '₹6,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹8,000', '53%', '1',
            '₹15,000', '₹7,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1048', '₹32,000', 'Active', 'Kolhapur', 'Today, 11:20 AM'),
        _ManagerInvoice(
            'ST-1049', '₹24,500', 'Active', 'Belgav', 'Today, 01:15 PM'),
        _ManagerInvoice(
            'ST-1050', '₹14,000', 'Active', 'Mudaltittha', 'Today, 03:00 PM'),
        _ManagerInvoice(
            'ST-1051', '₹8,000', 'Active', 'Examba', 'Today, 04:10 PM'),
      ],
    ),
    DashboardPeriodType.yesterday: const _ManagerPeriodData(
      actualSales: '₹54,200',
      achievement: '68%',
      remaining: '32%',
      bills: '4',
      orders: '3',
      avgOrder: '₹18,060',
      discount: '4.8%',
      visits: '9',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹24,000', '80%', '2',
            '₹30,000', '₹6,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹15,200', '76%', '1',
            '₹20,000', '₹4,800'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹10,000', '67%', '1',
            '₹15,000', '₹5,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹5,000', '50%', '0',
            '₹10,000', '₹5,000'),
      ],
      invoices: [
        _ManagerInvoice('ST-1046', '₹24,000', 'Active', 'Kolhapur',
            'Yesterday, 02:40 PM'),
        _ManagerInvoice(
            'ST-1047', '₹15,200', 'Active', 'Belgav', 'Yesterday, 04:30 PM'),
        _ManagerInvoice('ST-1045', '₹10,000', 'Active', 'Mudaltittha',
            'Yesterday, 05:10 PM'),
        _ManagerInvoice(
            'ST-1044', '₹5,000', 'Active', 'Belgav', 'Yesterday, 06:00 PM'),
      ],
    ),
    DashboardPeriodType.thisWeek: const _ManagerPeriodData(
      actualSales: '₹4.35 L',
      achievement: '79%',
      remaining: '21%',
      bills: '16',
      orders: '11',
      avgOrder: '₹39,500',
      discount: '5.6%',
      visits: '32',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹1.45 L', '90%', '5',
            '₹1.60 L', '₹15,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹1.25 L', '83%', '4',
            '₹1.50 L', '₹25,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹0.95 L', '76%', '4',
            '₹1.25 L', '₹30,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹0.70 L', '70%', '3',
            '₹1.00 L', '₹30,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1042', '₹68,500', 'Active', 'Kolhapur', 'Mon, 10:30 AM'),
        _ManagerInvoice(
            'ST-1043', '₹42,800', 'Active', 'Kolhapur', 'Tue, 02:15 PM'),
        _ManagerInvoice(
            'ST-1044', '₹31,200', 'Active', 'Belgav', 'Wed, 11:00 AM'),
        _ManagerInvoice(
            'ST-1045', '₹27,800', 'Active', 'Examba', 'Thu, 04:45 PM'),
        _ManagerInvoice(
            'ST-1046', '₹54,000', 'Active', 'Mudaltittha', 'Fri, 03:20 PM'),
      ],
    ),
    DashboardPeriodType.lastWeek: const _ManagerPeriodData(
      actualSales: '₹3.90 L',
      achievement: '74%',
      remaining: '26%',
      bills: '13',
      orders: '9',
      avgOrder: '₹43,300',
      discount: '5.2%',
      visits: '28',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹1.30 L', '86%', '4',
            '₹1.50 L', '₹20,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹1.10 L', '79%', '3',
            '₹1.40 L', '₹30,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹0.85 L', '71%', '3',
            '₹1.20 L', '₹35,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹0.65 L', '65%', '3',
            '₹1.00 L', '₹35,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1035', '₹72,000', 'Active', 'Kolhapur', 'Last week'),
        _ManagerInvoice(
            'ST-1036', '₹58,000', 'Active', 'Belgav', 'Last week'),
        _ManagerInvoice(
            'ST-1037', '₹41,000', 'Active', 'Mudaltittha', 'Last week'),
        _ManagerInvoice(
            'ST-1038', '₹34,000', 'Active', 'Examba', 'Last week'),
      ],
    ),
    DashboardPeriodType.thisMonth: const _ManagerPeriodData(
      actualSales: '₹16.78 L',
      achievement: '82%',
      remaining: '18%',
      bills: '48',
      orders: '32',
      avgOrder: '₹52,400',
      discount: '6.4%',
      visits: '86',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹5.52 L', '92%', '14',
            '₹6.00 L', '₹48,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹5.04 L', '84%', '12',
            '₹6.00 L', '₹96,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹3.70 L', '74%', '11',
            '₹5.00 L', '₹1,30,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹2.52 L', '63%', '11',
            '₹4.00 L', '₹1,48,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1042', '₹68,500', 'Active', 'Kolhapur', '21 Oct, 04:00 PM'),
        _ManagerInvoice(
            'ST-1043', '₹42,800', 'Active', 'Kolhapur', '20 Oct, 02:15 PM'),
        _ManagerInvoice(
            'ST-1044', '₹31,200', 'Active', 'Belgav', '19 Oct, 11:30 AM'),
        _ManagerInvoice(
            'ST-1045', '₹27,800', 'Active', 'Examba', '18 Oct, 05:00 PM'),
        _ManagerInvoice('ST-1046', '₹85,000', 'Active', 'Mudaltittha',
            '17 Oct, 01:20 PM'),
        _ManagerInvoice(
            'ST-1047', '₹62,000', 'Active', 'Kolhapur', '16 Oct, 10:45 AM'),
      ],
    ),
    DashboardPeriodType.lastMonth: const _ManagerPeriodData(
      actualSales: '₹15.20 L',
      achievement: '80%',
      remaining: '20%',
      bills: '44',
      orders: '29',
      avgOrder: '₹52,400',
      discount: '6.1%',
      visits: '81',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹5.10 L', '89%', '13',
            '₹5.75 L', '₹65,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹4.60 L', '81%', '11',
            '₹5.70 L', '₹1,10,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹3.35 L', '71%', '10',
            '₹4.70 L', '₹1,35,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹2.15 L', '58%', '10',
            '₹3.70 L', '₹1,55,000'),
      ],
      invoices: [
        _ManagerInvoice('ST-1020', '₹92,000', 'Active', 'Kolhapur', 'Sep 28'),
        _ManagerInvoice('ST-1021', '₹64,500', 'Active', 'Belgav', 'Sep 25'),
        _ManagerInvoice('ST-1022', '₹48,000', 'Active', 'Mudaltittha', 'Sep 22'),
        _ManagerInvoice('ST-1023', '₹36,000', 'Active', 'Examba', 'Sep 18'),
      ],
    ),
    DashboardPeriodType.customDate: const _ManagerPeriodData(
      actualSales: '₹1.15 L',
      achievement: '78%',
      remaining: '22%',
      bills: '4',
      orders: '3',
      avgOrder: '₹38,300',
      discount: '5.0%',
      visits: '8',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹48,000', '84%', '2',
            '₹57,000', '₹9,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹36,000', '78%', '1',
            '₹46,000', '₹10,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹21,000', '70%', '1',
            '₹30,000', '₹9,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹10,000', '50%', '0',
            '₹20,000', '₹10,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1040', '₹48,000', 'Active', 'Kolhapur', 'Selected date'),
        _ManagerInvoice(
            'ST-1041', '₹36,000', 'Active', 'Belgav', 'Selected date'),
        _ManagerInvoice(
            'ST-1039', '₹21,000', 'Active', 'Mudaltittha', 'Selected date'),
      ],
    ),
    DashboardPeriodType.customRange: const _ManagerPeriodData(
      actualSales: '₹5.60 L',
      achievement: '81%',
      remaining: '19%',
      bills: '18',
      orders: '12',
      avgOrder: '₹46,600',
      discount: '5.4%',
      visits: '38',
      salesmen: [
        _ManagerSalesman('Surbhi Sikchi', 'Kolhapur', '₹1.90 L', '89%', '6',
            '₹2.13 L', '₹23,000'),
        _ManagerSalesman('Sudarshan Anuse', 'Belgav', '₹1.65 L', '83%', '5',
            '₹1.98 L', '₹33,000'),
        _ManagerSalesman('Akshay Kurne', 'Mudaltittha', '₹1.20 L', '75%', '4',
            '₹1.60 L', '₹40,000'),
        _ManagerSalesman('Archana Kumbhar', 'Examba', '₹0.85 L', '65%', '3',
            '₹1.30 L', '₹45,000'),
      ],
      invoices: [
        _ManagerInvoice(
            'ST-1042', '₹68,500', 'Active', 'Kolhapur', 'Custom range'),
        _ManagerInvoice(
            'ST-1043', '₹42,800', 'Active', 'Kolhapur', 'Custom range'),
        _ManagerInvoice(
            'ST-1044', '₹31,200', 'Active', 'Belgav', 'Custom range'),
        _ManagerInvoice(
            'ST-1045', '₹27,800', 'Active', 'Examba', 'Custom range'),
      ],
    ),
  };

  _ManagerPeriodData get _currentData {
    final type = _currentFilter.type;
    return _periodData[type] ?? _periodData[DashboardPeriodType.thisMonth]!;
  }

  bool _locationMatches(String location) {
    if (_selectedLocation == 'All locations') return true;
    return location.toLowerCase() == _selectedLocation.toLowerCase();
  }

  List<_ManagerSalesman> get _filteredSalesmen {
    final source = _currentFilter.type == DashboardPeriodType.thisMonth &&
            _liveSalesmen.isNotEmpty
        ? _liveSalesmen
        : _currentData.salesmen;
    var list =
        source.where((salesman) => _locationMatches(salesman.branch)).toList();

    if (_salesmanSearchQuery.isNotEmpty) {
      final query = _salesmanSearchQuery.toLowerCase();
      list = list.where((s) => s.name.toLowerCase().contains(query)).toList();
    }

    if (_salesmanFilterType == 'Top (>=80%)') {
      list = list.where((s) => _parseAchievement(s.achievement) >= 80).toList();
    } else if (_salesmanFilterType == 'Attention (<80%)') {
      list = list.where((s) => _parseAchievement(s.achievement) < 80).toList();
    }

    return list;
  }

  List<_ManagerInvoice> get _filteredInvoices {
    final source = _managerInvoicesLoaded ? _liveInvoices : _currentData.invoices;
    var list = source
        .where((invoice) => _locationMatches(invoice.branch))
        .toList();

    if (_invoiceSearchQuery.isNotEmpty) {
      final query = _invoiceSearchQuery.toLowerCase();
      list = list
          .where((inv) =>
              inv.number.toLowerCase().contains(query) ||
              inv.branch.toLowerCase().contains(query))
          .toList();
    }

    if (_invoiceStatusFilter == 'Outstanding') {
      list = list.where((inv) => inv.outstandingAmount > 0).toList();
    } else if (_invoiceStatusFilter != 'All') {
      list = list
          .where((inv) =>
              inv.status.toLowerCase() == _invoiceStatusFilter.toLowerCase())
          .toList();
    }

    return list;
  }

  double _parseAchievement(String achievement) {
    return double.tryParse(achievement.replaceAll('%', '').trim()) ?? 0;
  }

  @override
  void initState() {
    super.initState();
    final assigned = AppUser.sharedInstance.location.trim();
    _selectedLocation = assigned.isNotEmpty ? assigned : 'All locations';
    _loadSalesmenFromApi();
    _loadNotConvertedLeads();
  }

  Future<void> _loadNotConvertedLeads() async {
    if (_isLoadingLeads) return;
    setState(() => _isLoadingLeads = true);
    final visitors = await VisitorService.fetchVisitors(
      ownerId: AppUser.sharedInstance.id,
      isConverted: false,
    );
    final notConverted = visitors.where((v) => !v.isConverted).toList();
    if (mounted) {
      setState(() {
        _notConvertedLeads = notConverted.isNotEmpty
            ? notConverted
            : _fallbackNotConvertedLeads();
        _isLoadingLeads = false;
      });
    }
  }

  int get _pendingLeadsCount {
    final list = _notConvertedLeads.isNotEmpty
        ? _notConvertedLeads
        : _fallbackNotConvertedLeads();
    if (_selectedLocation == 'All locations') {
      return list.length;
    }
    final filtered = list
        .where((v) =>
            (v.receptionistLocation ?? '').toLowerCase() ==
            _selectedLocation.toLowerCase())
        .toList();
    return filtered.isNotEmpty ? filtered.length : list.length;
  }

  void _openNotConvertedLeads() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _ManagerNotConvertedLeadsScreen(
          initialLocation: _selectedLocation,
        ),
      ),
    );
  }

  static List<VisitorItem> _fallbackNotConvertedLeads() => [
        VisitorItem(
          id: 101,
          receptionistId: 1,
          visitorName: 'Mahesh Patil',
          contact: '9822014589',
          isConverted: false,
          reason:
              'Looking for 800x1600 glazed vitrified tiles, currently out of stock',
          salesmanId: 234,
          salesmanName: 'Surbhi Sikchi',
          receptionistName: 'Sneha Jadhav',
          receptionistLocation: 'Kolhapur',
          createdAt: '2026-10-25 11:30:00',
        ),
        VisitorItem(
          id: 102,
          receptionistId: 2,
          visitorName: 'Rajesh Kulkarni',
          contact: '9423187654',
          isConverted: false,
          reason:
              'Price comparison with local competitor; awaiting discount approval',
          salesmanId: 235,
          salesmanName: 'Sudarshan Anuse',
          receptionistName: 'Pooja Mane',
          receptionistLocation: 'Belgav',
          createdAt: '2026-10-25 14:15:00',
        ),
        VisitorItem(
          id: 103,
          receptionistId: 3,
          visitorName: 'Amit Deshmukh',
          contact: '9890123456',
          isConverted: false,
          reason: 'Sanitaryware catalogue selection pending architect approval',
          salesmanId: 236,
          salesmanName: 'Akshay Kurne',
          receptionistName: 'Kavita Shinde',
          receptionistLocation: 'Mudaltittha',
          createdAt: '2026-10-24 16:45:00',
        ),
        VisitorItem(
          id: 104,
          receptionistId: 4,
          visitorName: 'Vikram Shinde',
          contact: '9765432109',
          isConverted: false,
          reason: 'Delivery lead time longer than required project deadline',
          salesmanId: 237,
          salesmanName: 'Archana Kumbhar',
          receptionistName: 'Sunita Chavan',
          receptionistLocation: 'Examba',
          createdAt: '2026-10-23 10:20:00',
        ),
      ];

  Future<void> _loadSalesmenFromApi() async {
    if (_loadingSalesmen) return;
    setState(() => _loadingSalesmen = true);
    final response = await Request.sharedInstance.postRequest(
      {
        'target_type': 'monthly',
        'target_period':
            '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}',
        'manager_id': AppUser.sharedInstance.id,
        'location': AppUser.sharedInstance.location,
      },
      APIConstant.ownerSalesmenPerformance,
    );
    if (!mounted) return;
    if (response.status && response.body is List) {
      final loaded = <_ManagerSalesman>[];
      final loadedInvoices = <_ManagerInvoice>[];
      for (final item in response.body as List) {
        if (item is! Map) continue;
        final row = Map<String, dynamic>.from(item);
        final name = '${row['salesman_name'] ?? ''}'.trim();
        final branch = '${row['location'] ?? ''}'.trim();
        if (name.isEmpty || branch.isEmpty || !_locationMatches(branch)) {
          continue;
        }
        final actual = _formatCurrency(row['actual_sales']);
        final target = _formatCurrency(row['target_amount']);
        final achievement = _formatPercent(row['achievement_pct']);
        loaded.add(_ManagerSalesman(
          name,
          branch,
          actual,
          achievement,
          '${row['invoice_count'] ?? 0}',
          target,
          _formatCurrency(row['variance_amount']),
          int.tryParse('${row['salesman_id'] ?? ''}'),
        ));
        final salesmanId = int.tryParse('${row['salesman_id'] ?? ''}');
        final rowInvoices = row['invoices'];
        if (salesmanId != null && rowInvoices is List) {
          for (final invoiceItem in rowInvoices) {
            if (invoiceItem is! Map) continue;
            final invoice = Map<String, dynamic>.from(invoiceItem);
            final paymentStatus = '${invoice['payment_status'] ?? ''}'.trim();
            final invoiceStatus = '${invoice['status'] ?? 'Posted'}'.trim();
            final displayStatus = paymentStatus.isNotEmpty
                ? paymentStatus
                : (invoiceStatus.toLowerCase() == 'posted'
                    ? 'Paid'
                    : (invoiceStatus.isNotEmpty ? invoiceStatus : 'Paid'));
            loadedInvoices.add(_ManagerInvoice(
              '${invoice['invoice_number'] ?? ''}',
              _formatCurrency(invoice['amount']),
              displayStatus,
              '${invoice['branch'] ?? branch}',
              '${invoice['invoice_date'] ?? ''}',
              salesmanId,
              double.tryParse('${invoice['outstanding_amount'] ?? 0}') ?? 0,
            ));
          }
        }
      }
      loaded.sort((a, b) => _parseAchievement(b.achievement)
          .compareTo(_parseAchievement(a.achievement)));
      _liveSalesmen = loaded;
      if (_currentFilter.type == DashboardPeriodType.thisMonth) {
        _liveInvoices = loadedInvoices;
        _managerInvoicesLoaded = true;
      }
    }
    setState(() => _loadingSalesmen = false);
  }

  String _formatPercent(dynamic value) =>
      '${(double.tryParse('$value') ?? 0).toStringAsFixed(0)}%';

  String _formatCurrency(dynamic value) {
    final amount = double.tryParse('$value') ?? 0;
    if (amount == amount.roundToDouble()) return '₹${amount.toInt()}';
    return '₹${amount.toStringAsFixed(2)}';
  }

  void _applyFilter(DashboardFilter filter) {
    setState(() {
      _currentFilter = filter;
    });
  }

  void _selectLocation(String location) {
    final assigned = AppUser.sharedInstance.location.trim();
    if (assigned.isNotEmpty &&
        location.toLowerCase() != assigned.toLowerCase()) {
      return;
    }
    setState(() {
      _selectedLocation = location;
    });
  }

  Future<void> _pickSingleDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _currentFilter.startDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: 'Select Past Date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xff1769aa),
              onPrimary: Colors.white,
              onSurface: Color(0xff16233b),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _applyFilter(DashboardFilter.singleDate(picked));
    }
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final initialRange = _currentFilter.startDate != null &&
            _currentFilter.endDate != null
        ? DateTimeRange(
            start: _currentFilter.startDate!, end: _currentFilter.endDate!)
        : DateTimeRange(start: now.subtract(const Duration(days: 7)), end: now);

    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: initialRange,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: 'Select Date Range (Past Weeks / Months)',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xff1769aa),
              onPrimary: Colors.white,
              onSurface: Color(0xff16233b),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _applyFilter(DashboardFilter.range(picked.start, picked.end));
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _ManagerFilterBottomSheet(
        currentFilter: _currentFilter,
        onSelectPreset: (filter) {
          Navigator.pop(ctx);
          _applyFilter(filter);
        },
        onPickDate: () {
          Navigator.pop(ctx);
          _pickSingleDate();
        },
        onPickDateRange: () {
          Navigator.pop(ctx);
          _pickDateRange();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: _selectedIndex == 3
          ? null
          : AppBar(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xff16233b),
              elevation: 0,
              title: Text(
                ['Sales Manager', 'Salesmen', 'Invoices'][_selectedIndex],
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: const Color(0xff16233b),
                ),
              ),
              actions: const [
                SizedBox(width: 8),
              ],
            ),
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xff1769aa),
        unselectedItemColor: const Color(0xff7c8798),
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
        backgroundColor: Colors.white,
        elevation: 8,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups_rounded),
            label: 'Salesmen',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Invoices',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    try {
      switch (_selectedIndex) {
        case 0:
          return _buildDashboard();
        case 1:
          return _buildSalesmen();
        case 2:
          return _buildInvoices();
        case 3:
        default:
          return const Profilescreen();
      }
    } catch (error, stackTrace) {
      debugPrint('Sales Manager dashboard build failed: $error\n$stackTrace');
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42, color: Colors.orange),
              const SizedBox(height: 12),
              const Text('Dashboard could not be loaded',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('$error',
                  textAlign: TextAlign.center,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xff68758b))),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => setState(() {}),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildDashboard() {
    final data = _currentData;
    final salesmen = _filteredSalesmen;
    final invoices = _filteredInvoices;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Greeting Card
        _buildGreetingBanner(),
        const SizedBox(height: 12),

        // Date selection filter bar (Same as Owner role)
        _ManagerFilterBar(
          currentFilter: _currentFilter,
          onSelectFilter: _applyFilter,
          onMoreTap: _showFilterBottomSheet,
        ),
        const SizedBox(height: 12),

        // Location selection filter card (Same UI consistency)
        _ManagerLocationFilter(
          selectedLocation: _selectedLocation,
          assignedLocation: AppUser.sharedInstance.location,
          onChanged: _selectLocation,
        ),
        const SizedBox(height: 16),

        // Section: Key KPIs
        const _ManagerSectionTitle('Performance Overview'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ManagerMetricCard(
                label: 'Actual sales',
                value: data.actualSales,
                icon: Icons.currency_rupee,
                iconColor: const Color(0xff1769aa),
                badge: 'Period total',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ManagerMetricCard(
                label: 'Achievement',
                value: data.achievement,
                icon: Icons.trending_up,
                iconColor: const Color(0xff169c70),
                badge: 'Target progress',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ManagerMetricCard(
                label: 'Remaining gap',
                value: data.remaining,
                icon: Icons.flag_outlined,
                iconColor: const Color(0xffe5a329),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ManagerMetricCard(
                label: 'Total bills',
                value: data.bills,
                icon: Icons.receipt_long_outlined,
                iconColor: const Color(0xff2f73d9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Team overview
        const _ManagerSectionTitle('Team Overview', 'Operations summary'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _managerCardDecoration(),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ManagerMiniMetricTile(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Orders booked',
                      value: data.orders,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ManagerMiniMetricTile(
                      icon: Icons.analytics_outlined,
                      label: 'Average order',
                      value: data.avgOrder,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ManagerMiniMetricTile(
                      icon: Icons.percent_outlined,
                      label: 'Average discount',
                      value: data.discount,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ManagerMiniMetricTile(
                      icon: Icons.assignment_ind_outlined,
                      label: 'Pending leads',
                      value: '$_pendingLeadsCount',
                      onTap: _openNotConvertedLeads,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Target Achievement Bar Chart
        _ManagerSectionTitle(
          'Target Achievement',
          'Salesman progress (${_currentFilter.label})',
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _managerCardDecoration(),
          child: _ManagerBarChart(salesmen: salesmen),
        ),
        const SizedBox(height: 18),

        // Salesman performance listing (Modern card list)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _ManagerSectionTitle('Salesman Performance'),
            ),
            TextButton(
              onPressed: () => setState(() => _selectedIndex = 1),
              child: const Text(
                'View all',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff1769aa),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...salesmen.map((salesman) => _buildSalesmanDashboardItem(salesman)),
        const SizedBox(height: 16),

        // Team activity
        const _ManagerSectionTitle('Team Activity', 'Conversion & Incentives'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _managerCardDecoration(),
          child: const Column(
            children: [
              _ManagerDataRow(
                label: 'Enquiry conversion',
                value: '38%',
                icon: Icons.swap_horiz_outlined,
              ),
              Divider(height: 16),
              _ManagerDataRow(
                label: 'Incentive accrued',
                value: '₹42,800',
                icon: Icons.payments_outlined,
              ),
              Divider(height: 16),
              _ManagerDataRow(
                label: 'Pending follow-ups',
                value: '7',
                icon: Icons.pending_actions_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Exceptions
        const _ManagerSectionTitle('Management Attention', 'Requires review'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _managerCardDecoration(),
          child: const Column(
            children: [
              _ManagerExceptionRow('Salesmen below target',
                  'Archana Kumbhar (63%)', Colors.orange),
              Divider(height: 16),
              _ManagerExceptionRow('High discount sales',
                  '3 invoices > 10% discount', Colors.red),
              Divider(height: 16),
              _ManagerExceptionRow(
                  'Low margin items', '2 orders pending review', Colors.red),
              Divider(height: 16),
              _ManagerExceptionRow('Pending follow-ups',
                  '7 customer quotes expiring', Colors.orange),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Invoice Status Summary
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: _ManagerSectionTitle('Invoice Status'),
            ),
            TextButton(
              onPressed: () => setState(() => _selectedIndex = 2),
              child: const Text(
                'View invoices',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff1769aa),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: _managerCardDecoration(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ManagerStatusValue(
                label: 'Total invoices',
                value: '${invoices.length}',
                color: const Color(0xff1769aa),
              ),
              Container(width: 1, height: 36, color: const Color(0xffedf1f7)),
              _ManagerStatusValue(
                label: 'Active invoices',
                value: '${invoices.where((i) => i.status == 'Active').length}',
                color: const Color(0xff169c70),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGreetingBanner() {
    final name = AppUser.sharedInstance.name.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xff1769aa), Color(0xff0e4a7b)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x241769aa),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'M',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome${name.isNotEmpty ? ', $name' : ''}',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Sales Manager · Team Monitoring Dashboard',
                  style: TextStyle(
                    color: Color(0xffd0e2ff),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesmanDashboardItem(_ManagerSalesman salesman) {
    final pct = _parseAchievement(salesman.achievement);
    final isTop = pct >= 80;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _managerCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isTop ? const Color(0xffeef7f2) : const Color(0xfffff8ec),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                _getInitials(salesman.name),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color:
                      isTop ? const Color(0xff169c70) : const Color(0xffd97706),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  salesman.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.storefront_outlined,
                        size: 12, color: Color(0xff7c8798)),
                    const SizedBox(width: 4),
                    Text(
                      salesman.branch,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xff7c8798)),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '· ${salesman.invoiceCount} bills',
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xff7c8798)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                salesman.actual,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: const Color(0xff16233b),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      isTop ? const Color(0xffeef7f2) : const Color(0xfffff8ec),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  salesman.achievement,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isTop
                        ? const Color(0xff169c70)
                        : const Color(0xffd97706),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Proper Salesmen Directory Screen
  Widget _buildSalesmen() {
    final salesmen = _filteredSalesmen;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Top Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Salesmen Directory',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xff16233b),
              ),
            ),
            Text(
              '${salesmen.length} salesmen in ${_selectedLocation == 'All locations' ? 'all branches' : _selectedLocation}',
              style:
                  const TextStyle(fontSize: 12, color: Color(0xff68758b)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Date selection filter bar
        _ManagerFilterBar(
          currentFilter: _currentFilter,
          onSelectFilter: _applyFilter,
          onMoreTap: _showFilterBottomSheet,
        ),
        const SizedBox(height: 14),

        // Search Field
        Container(
          decoration: _managerCardDecoration(),
          child: TextField(
            onChanged: (val) => setState(() => _salesmanSearchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search salesman by name...',
              hintStyle:
                  const TextStyle(fontSize: 13, color: Color(0xff94a3b8)),
              prefixIcon:
                  const Icon(Icons.search, size: 20, color: Color(0xff68758b)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              suffixIcon: _salesmanSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () =>
                          setState(() => _salesmanSearchQuery = ''),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterPill('All', _salesmanFilterType == 'All', () {
                setState(() => _salesmanFilterType = 'All');
              }),
              const SizedBox(width: 8),
              _buildFilterPill(
                  'Top (>=80%)', _salesmanFilterType == 'Top (>=80%)', () {
                setState(() => _salesmanFilterType = 'Top (>=80%)');
              }),
              const SizedBox(width: 8),
              _buildFilterPill(
                  'Attention (<80%)', _salesmanFilterType == 'Attention (<80%)',
                  () {
                setState(() => _salesmanFilterType = 'Attention (<80%)');
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Salesmen Cards
        if (salesmen.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: _managerCardDecoration(),
            child: const Column(
              children: [
                Icon(Icons.person_search_outlined,
                    size: 48, color: Color(0xffa0aec0)),
                SizedBox(height: 8),
                Text(
                  'No salesmen found',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: Color(0xff4a5568)),
                ),
                SizedBox(height: 4),
                Text(
                  'Try adjusting your search or location filter',
                  style: TextStyle(fontSize: 12, color: Color(0xff718096)),
                ),
              ],
            ),
          )
        else
          ...salesmen.map((salesman) => _buildSalesmanCard(salesman)),
      ],
    );
  }

  Widget _buildSalesmanCard(_ManagerSalesman salesman) {
    final pct = _parseAchievement(salesman.achievement);
    final isTop = pct >= 80;
    final sourceInvoices = _managerInvoicesLoaded ? _liveInvoices : _currentData.invoices;
    final salesmanInvoices = sourceInvoices.where((inv) =>
        salesman.salesmanId != null && inv.salesmanId == salesman.salesmanId).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: _managerCardDecoration(),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isTop
                    ? [const Color(0xff169c70), const Color(0xff2ca879)]
                    : [const Color(0xffd97706), const Color(0xfff59e0b)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                _getInitials(salesman.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          title: Text(
            salesman.name,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: const Color(0xff16233b),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xfff0f4f8),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on,
                          size: 10, color: Color(0xff576579)),
                      const SizedBox(width: 3),
                      Text(
                        salesman.branch,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff576579),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isTop
                        ? const Color(0xffeef7f2)
                        : const Color(0xfffff8ec),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${salesman.achievement} Target',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isTop
                          ? const Color(0xff169c70)
                          : const Color(0xffd97706),
                    ),
                  ),
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 12),
            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progress vs Monthly Target',
                        style:
                            TextStyle(fontSize: 11, color: Color(0xff68758b))),
                    Text(salesman.achievement,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isTop
                                ? const Color(0xff169c70)
                                : const Color(0xffd97706))),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (pct / 100).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: const Color(0xffedf1f7),
                    valueColor: AlwaysStoppedAnimation<Color>(isTop
                        ? const Color(0xff169c70)
                        : const Color(0xffd97706)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 4 Mini Metrics
            Row(
              children: [
                Expanded(
                  child: _buildSubMetricTile(
                      'Actual Sales', salesman.actual, const Color(0xff16233b)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSubMetricTile(
                      'Target', salesman.target, const Color(0xff1769aa)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSubMetricTile(
                      'Gap', salesman.gap, Colors.red.shade700),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildSubMetricTile(
                      'Bills', salesman.invoiceCount, const Color(0xff2ca879)),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Assigned Branch Invoices
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Branch Invoices (${salesmanInvoices.length})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xff16233b),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (salesmanInvoices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No active invoices in this branch for the period.',
                    style: TextStyle(fontSize: 11, color: Color(0xff8c9ba5))),
              )
            else
              ...salesmanInvoices.map(
                (inv) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xfff8fafc),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xffe8edf5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_outlined,
                          size: 16, color: Color(0xff1769aa)),
                      const SizedBox(width: 8),
                      Text(
                        inv.number,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        inv.timestamp,
                        style: const TextStyle(
                            fontSize: 10, color: Color(0xff8896a6)),
                      ),
                      const Spacer(),
                      Text(
                        inv.amount,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusPill(inv.status),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Proper Invoices Listing Screen
  Widget _buildInvoices() {
    final invoices = _filteredInvoices;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Top Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice Records',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xff16233b),
              ),
            ),
            Text(
              '${invoices.length} invoices in ${_selectedLocation == 'All locations' ? 'all branches' : _selectedLocation}',
              style:
                  const TextStyle(fontSize: 12, color: Color(0xff68758b)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Date selection filter bar
        _ManagerFilterBar(
          currentFilter: _currentFilter,
          onSelectFilter: _applyFilter,
          onMoreTap: _showFilterBottomSheet,
        ),
        const SizedBox(height: 14),

        // Search Field
        Container(
          decoration: _managerCardDecoration(),
          child: TextField(
            onChanged: (val) => setState(() => _invoiceSearchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search by invoice number (e.g. ST-1042)...',
              hintStyle:
                  const TextStyle(fontSize: 13, color: Color(0xff94a3b8)),
              prefixIcon:
                  const Icon(Icons.search, size: 20, color: Color(0xff68758b)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              suffixIcon: _invoiceSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => setState(() => _invoiceSearchQuery = ''),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Status Filter Pills
        Row(
          children: [
            _buildFilterPill('All', _invoiceStatusFilter == 'All', () {
              setState(() => _invoiceStatusFilter = 'All');
            }),
            const SizedBox(width: 8),
            _buildFilterPill(
                'Outstanding', _invoiceStatusFilter == 'Outstanding', () {
              setState(() => _invoiceStatusFilter = 'Outstanding');
            }),
          ],
        ),
        const SizedBox(height: 14),

        // Invoice Cards
        if (invoices.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: _managerCardDecoration(),
            child: const Column(
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 48, color: Color(0xffa0aec0)),
                SizedBox(height: 8),
                Text(
                  'No invoices found',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: Color(0xff4a5568)),
                ),
                SizedBox(height: 4),
                Text(
                  'Try adjusting your search or status filter',
                  style: TextStyle(fontSize: 12, color: Color(0xff718096)),
                ),
              ],
            ),
          )
        else
          ...invoices.map((invoice) => _buildInvoiceCard(invoice)),
      ],
    );
  }

  Widget _buildInvoiceCard(_ManagerInvoice invoice) {
    Color statusColor;
    Color statusBg;
    switch (invoice.status.toLowerCase()) {
      case 'paid':
        statusColor = const Color(0xff169c70);
        statusBg = const Color(0xffeef7f2);
        break;
      case 'partially paid':
        statusColor = const Color(0xffd97706);
        statusBg = const Color(0xfffffbeb);
        break;
      case 'unpaid':
        statusColor = const Color(0xffdc2626);
        statusBg = const Color(0xfffef2f2);
        break;
      default:
        statusColor = const Color(0xff1769aa);
        statusBg = const Color(0xffeff6ff);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: _managerCardDecoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.receipt_outlined,
                color: statusColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      invoice.number,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xff16233b),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xfff0f4f8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        invoice.branch,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff576579),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  invoice.timestamp,
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xff8896a6)),
                ),
                if (invoice.outstandingAmount > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Due: ${_formatCurrency(invoice.outstandingAmount)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xffc2410c),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                invoice.amount,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: const Color(0xff16233b),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  invoice.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff1769aa) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected ? const Color(0xff1769aa) : const Color(0xffdde3ec),
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x331769aa),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xff576579),
          ),
        ),
      ),
    );
  }

  Widget _buildSubMetricTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffe8edf5)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xff7c8798)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color c;
    switch (status.toLowerCase()) {
      case 'paid':
        c = const Color(0xff169c70);
        break;
      case 'partially paid':
        c = const Color(0xffd97706);
        break;
      case 'unpaid':
        c = const Color(0xffdc2626);
        break;
      default:
        c = const Color(0xff1769aa);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: c.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: c),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'SM';
    if (parts.length == 1) {
      return parts[0].substring(0, math.min(2, parts[0].length)).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

// Data Model Structs
class _ManagerPeriodData {
  final String actualSales;
  final String achievement;
  final String remaining;
  final String bills;
  final String orders;
  final String avgOrder;
  final String discount;
  final String visits;
  final List<_ManagerSalesman> salesmen;
  final List<_ManagerInvoice> invoices;

  const _ManagerPeriodData({
    required this.actualSales,
    required this.achievement,
    required this.remaining,
    required this.bills,
    required this.orders,
    required this.avgOrder,
    required this.discount,
    required this.visits,
    required this.salesmen,
    required this.invoices,
  });
}

class _ManagerSalesman {
  final String name;
  final String branch;
  final String actual;
  final String achievement;
  final String invoiceCount;
  final String target;
  final String gap;
  final int? salesmanId;

  const _ManagerSalesman(
    this.name,
    this.branch,
    this.actual,
    this.achievement,
    this.invoiceCount, [
    this.target = '₹6.00 L',
    this.gap = '₹48,000',
    this.salesmanId,
  ]);
}

class _ManagerInvoice {
  final String number;
  final String amount;
  final String status;
  final String branch;
  final String timestamp;
  final int? salesmanId;
  final double outstandingAmount;

  const _ManagerInvoice(
    this.number,
    this.amount,
    this.status,
    this.branch, [
    this.timestamp = 'Today',
    this.salesmanId,
    this.outstandingAmount = 0,
  ]);
}

// Shared UI Components (Identical to Owner role consistency)
BoxDecoration _managerCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0d20304a),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ],
    );

class _ManagerFilterBar extends StatelessWidget {
  final DashboardFilter currentFilter;
  final Function(DashboardFilter) onSelectFilter;
  final VoidCallback onMoreTap;

  const _ManagerFilterBar({
    required this.currentFilter,
    required this.onSelectFilter,
    required this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCustom = currentFilter.type == DashboardPeriodType.customDate ||
        currentFilter.type == DashboardPeriodType.customRange;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildChip(
            label: 'Today',
            selected: currentFilter.type == DashboardPeriodType.today,
            onTap: () => onSelectFilter(DashboardFilter.today()),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'This week',
            selected: currentFilter.type == DashboardPeriodType.thisWeek,
            onTap: () => onSelectFilter(DashboardFilter.thisWeek()),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'This month',
            selected: currentFilter.type == DashboardPeriodType.thisMonth,
            onTap: () => onSelectFilter(DashboardFilter.thisMonth()),
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: isCustom ? currentFilter.label : 'Past / Custom ▾',
            selected: isCustom,
            onTap: onMoreTap,
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xff1769aa) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xff1769aa) : const Color(0xffdde3ec),
          ),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x331769aa),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 14,
                  color: selected ? Colors.white : const Color(0xff576579)),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : const Color(0xff576579),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ManagerLocationFilter extends StatelessWidget {
  final String selectedLocation;
  final String assignedLocation;
  final ValueChanged<String> onChanged;

  const _ManagerLocationFilter({
    required this.selectedLocation,
    required this.assignedLocation,
    required this.onChanged,
  });

  void _showBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _ManagerLocationBottomSheet(
        selectedLocation: selectedLocation,
        assignedLocation: assignedLocation,
        onSelected: (loc) {
          Navigator.pop(ctx);
          onChanged(loc);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAll = selectedLocation == 'All locations';
    final displayName = isAll ? 'All Locations' : selectedLocation;

    return InkWell(
      onTap: () => _showBottomSheet(context),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isAll ? const Color(0xffdde3ec) : const Color(0xff9ec5e8),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0a16233b),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color:
                    isAll ? const Color(0xffedf3f9) : const Color(0xffe6f0fa),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.storefront_outlined,
                size: 18,
                color:
                    isAll ? const Color(0xff576579) : const Color(0xff1769aa),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BRANCH / SHOWROOM',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xff8c99ab),
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xff16233b),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded,
                color: Color(0xff68758b), size: 22),
          ],
        ),
      ),
    );
  }
}

class _ManagerLocationBottomSheet extends StatelessWidget {
  final String selectedLocation;
  final String assignedLocation;
  final ValueChanged<String> onSelected;

  const _ManagerLocationBottomSheet({
    required this.selectedLocation,
    required this.assignedLocation,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final locations = assignedLocation.trim().isEmpty
        ? const ['All locations', 'Kolhapur', 'Belgav', 'Mudaltittha', 'Examba']
        : <String>[assignedLocation.trim()];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Showroom',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xff16233b),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...locations.map((loc) {
            final isSelected =
                loc.toLowerCase() == selectedLocation.toLowerCase();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => onSelected(loc),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xffeff6ff)
                        : const Color(0xfffafbfc),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xff1769aa)
                          : const Color(0xffe5ebf3),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xff1769aa)
                              : const Color(0xffedf3f9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.location_on_rounded,
                          size: 18,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xff576579),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          loc,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff16233b),
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: Color(0xff1769aa), size: 20),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ManagerFilterBottomSheet extends StatelessWidget {
  final DashboardFilter currentFilter;
  final Function(DashboardFilter) onSelectPreset;
  final VoidCallback onPickDate;
  final VoidCallback onPickDateRange;

  const _ManagerFilterBottomSheet({
    required this.currentFilter,
    required this.onSelectPreset,
    required this.onPickDate,
    required this.onPickDateRange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Time Period',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xff16233b),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('DAY OPTIONS',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8c99ab),
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ManagerOptionTile(
                  label: 'Today',
                  isSelected: currentFilter.type == DashboardPeriodType.today,
                  onTap: () => onSelectPreset(DashboardFilter.today()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagerOptionTile(
                  label: 'Yesterday',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.yesterday,
                  onTap: () => onSelectPreset(DashboardFilter.yesterday()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagerOptionTile(
                  label: 'Pick Date 📅',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.customDate,
                  onTap: onPickDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('WEEK OPTIONS',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8c99ab),
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ManagerOptionTile(
                  label: 'This week',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.thisWeek,
                  onTap: () => onSelectPreset(DashboardFilter.thisWeek()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagerOptionTile(
                  label: 'Last week',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.lastWeek,
                  onTap: () => onSelectPreset(DashboardFilter.lastWeek()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('MONTH OPTIONS',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8c99ab),
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ManagerOptionTile(
                  label: 'This month',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.thisMonth,
                  onTap: () => onSelectPreset(DashboardFilter.thisMonth()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ManagerOptionTile(
                  label: 'Last month',
                  isSelected:
                      currentFilter.type == DashboardPeriodType.lastMonth,
                  onTap: () => onSelectPreset(DashboardFilter.lastMonth()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('CUSTOM HISTORICAL RANGE',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff8c99ab),
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          InkWell(
            onTap: onPickDateRange,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: currentFilter.type == DashboardPeriodType.customRange
                      ? const Color(0xff1769aa)
                      : const Color(0xffdde3ec),
                ),
                color: currentFilter.type == DashboardPeriodType.customRange
                    ? const Color(0xffeef5fb)
                    : const Color(0xfffafbfc),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range,
                      color: Color(0xff1769aa), size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentFilter.type == DashboardPeriodType.customRange
                              ? 'Active Range: ${currentFilter.label}'
                              : 'Select Custom Date Range',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Select any past start and end date',
                          style:
                              TextStyle(fontSize: 11, color: Color(0xff68758b)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      size: 14, color: Color(0xff8c99ab)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManagerOptionTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ManagerOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xff1769aa) : const Color(0xfff0f4f8),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xff2d3748),
          ),
        ),
      ),
    );
  }
}

class _ManagerSectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;

  const _ManagerSectionTitle(this.title, [this.subtitle]);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: const Color(0xff16233b),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty)
            Text(
              subtitle!,
              style: const TextStyle(fontSize: 11, color: Color(0xff7c8798)),
            ),
        ],
      );
}

class _ManagerMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final String? badge;

  const _ManagerMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: _managerCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: iconColor.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                if (badge != null)
                  Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: iconColor,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 19,
                color: const Color(0xff16233b),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xff68758b)),
            ),
          ],
        ),
      );
}

class _ManagerMiniMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ManagerMiniMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xfff8fafc),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xffe8edf5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xff1769aa).withAlpha(20),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: const Color(0xff1769aa), size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: const Color(0xff16233b),
                      ),
                    ),
                    if (onTap != null) ...[
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: Color(0xff1769aa),
                      ),
                    ],
                  ],
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 10, color: Color(0xff68758b)),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: content,
        ),
      );
    }
    return content;
  }
}

class _ManagerBarChart extends StatelessWidget {
  final List<_ManagerSalesman> salesmen;
  const _ManagerBarChart({required this.salesmen});

  double _value(String achievement) =>
      double.tryParse(achievement.replaceAll('%', '')) ?? 0;

  @override
  Widget build(BuildContext context) {
    if (salesmen.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: Text(
            'No salesman data for this location.',
            style: TextStyle(color: Color(0xff68758b)),
          ),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: salesmen.take(6).map((salesman) {
          final value = _value(salesman.achievement).clamp(0, 100).toDouble();
          final isTop = value >= 80;
          final color =
              isTop ? const Color(0xff169c70) : const Color(0xffd97706);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${value.toInt()}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 26,
                    height: math.max(10, 95 * value / 100),
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(6)),
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [color, color.withAlpha(120)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    salesman.name.trim().isEmpty
                        ? 'Salesman'
                        : salesman.name.trim().split(' ').first,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xff34445d),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ManagerDataRow extends StatelessWidget {
  final String label, value;
  final IconData icon;

  const _ManagerDataRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xff1769aa)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xff34445d)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: Color(0xff16233b),
            ),
          ),
        ],
      );
}

class _ManagerExceptionRow extends StatelessWidget {
  final String label, value;
  final Color color;

  const _ManagerExceptionRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xff34445d)),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      );
}

class _ManagerStatusValue extends StatelessWidget {
  final String label, value;
  final Color color;

  const _ManagerStatusValue({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Color(0xff68758b)),
          ),
        ],
      );
}

class _ManagerNotConvertedLeadsScreen extends StatefulWidget {
  final String initialLocation;

  const _ManagerNotConvertedLeadsScreen({
    this.initialLocation = 'All locations',
  });

  @override
  State<_ManagerNotConvertedLeadsScreen> createState() =>
      _ManagerNotConvertedLeadsScreenState();
}

class _ManagerNotConvertedLeadsScreenState
    extends State<_ManagerNotConvertedLeadsScreen> {
  List<VisitorItem> _leads = [];
  bool _isLoading = false;
  String _searchQuery = '';
  late String _currentLocation;

  final List<String> _branchOptions = const [
    'All locations',
    'Kolhapur',
    'Belgav',
    'Mudaltittha',
    'Examba',
  ];

  @override
  void initState() {
    super.initState();
    _currentLocation = widget.initialLocation;
    _loadLeads();
  }

  Future<void> _loadLeads() async {
    setState(() => _isLoading = true);
    final visitors = await VisitorService.fetchVisitors(
      ownerId: AppUser.sharedInstance.id,
      isConverted: false,
    );
    final notConverted = visitors.where((v) => !v.isConverted).toList();
    if (mounted) {
      setState(() {
        _leads = notConverted.isNotEmpty
            ? notConverted
            : _SalesManagerDashboardScreenState._fallbackNotConvertedLeads();
        _isLoading = false;
      });
    }
  }

  List<VisitorItem> get _filteredLeads {
    return _leads.where((v) {
      // Branch filter
      if (_currentLocation != 'All locations') {
        final loc = (v.receptionistLocation ?? '').toLowerCase();
        if (loc != _currentLocation.toLowerCase()) return false;
      }
      // Search filter
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return v.visitorName.toLowerCase().contains(q) ||
          v.contact.contains(q) ||
          (v.salesmanName ?? '').toLowerCase().contains(q) ||
          (v.reason ?? '').toLowerCase().contains(q) ||
          (v.receptionistLocation ?? '').toLowerCase().contains(q) ||
          (v.receptionistName ?? '').toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredLeads;
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: Text(
          'Not Converted Leads (${filtered.length})',
          style: GoogleFonts.poppins(
            color: const Color(0xff16233b),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xff16233b),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadLeads,
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search by customer, contact, or salesman...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
            // Branch Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _branchOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final branch = _branchOptions[index];
                  final isSelected =
                      _currentLocation.toLowerCase() == branch.toLowerCase();
                  return ChoiceChip(
                    label: Text(branch),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _currentLocation = branch);
                      }
                    },
                    selectedColor: const Color(0xff1769aa),
                    backgroundColor: Colors.white,
                    labelStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : const Color(0xff4b5563),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xff1769aa)
                            : const Color(0xffe2e8f0),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // List of Leads
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_ind_outlined,
                                  size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                _leads.isEmpty
                                    ? 'No not-converted leads tracked yet'
                                    : 'No matching leads found',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (ctx, idx) {
                            final v = filtered[idx];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 1.5,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // Row 1: Name & Status Badge
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            v.visitorName,
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xff16233b),
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade100,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.close,
                                                size: 14,
                                                color: Colors.orange.shade900,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Not Converted',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      Colors.orange.shade900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Row 2: Contact Details & Call Action
                                    Row(
                                      children: [
                                        const Icon(Icons.phone,
                                            size: 15, color: Colors.grey),
                                        const SizedBox(width: 6),
                                        Text(
                                          v.contact,
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const Spacer(),
                                        if (v.contact.isNotEmpty)
                                          InkWell(
                                            onTap: () async {
                                              final uri = Uri.parse(
                                                  'tel:${v.contact}');
                                              if (await canLaunchUrl(uri)) {
                                                await launchUrl(uri);
                                              }
                                            },
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3),
                                              decoration: BoxDecoration(
                                                color: const Color(0xffe8f4fd),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                    MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.call,
                                                      size: 12,
                                                      color:
                                                          Color(0xff1769aa)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    'Call',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          const Color(0xff1769aa),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),

                                    // Row 3: Reason for Pending Closure
                                    if (v.reason != null &&
                                        v.reason!.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xfff8fafc),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: const Color(0xffe8edf5)),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.info_outline,
                                                size: 15,
                                                color: Color(0xffe5a329)),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                'Reason: ${v.reason!}',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color:
                                                      const Color(0xff334155),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],

                                    // Row 4: Assigned Salesman
                                    if (v.salesmanName != null &&
                                        v.salesmanName!.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.support_agent,
                                              size: 15,
                                              color: Colors.blueGrey),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Salesman: ${v.salesmanName!}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.blueGrey.shade800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],

                                    // Row 5: Showroom / Receptionist
                                    if ((v.receptionistLocation != null &&
                                            v.receptionistLocation!
                                                .isNotEmpty) ||
                                        (v.receptionistName != null &&
                                            v.receptionistName!
                                                .isNotEmpty)) ...[
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(
                                              Icons.storefront_outlined,
                                              size: 15,
                                              color: Color(0xff1769aa)),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              '${v.receptionistLocation ?? ''}${v.receptionistName != null && v.receptionistName!.isNotEmpty ? ' · Tracked by ${v.receptionistName}' : ''}',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color:
                                                    const Color(0xff1769aa),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],

                                    // Row 6: Created Date
                                    if (v.createdAt.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Icon(Icons.calendar_today_outlined,
                                              size: 13,
                                              color: Colors.grey.shade500),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Created: ${v.createdAt}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: Colors.grey.shade600,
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
          ],
        ),
      ),
    );
  }
}
