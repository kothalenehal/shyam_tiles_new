import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'common/api_constant.dart';
import 'common/request.dart';
import 'model/user.dart';

/// Personal salesman dashboard. Values are loaded from the Admin Panel API.
class SalesmanDashboardScreen extends StatefulWidget {
  const SalesmanDashboardScreen({super.key});
  @override
  State<SalesmanDashboardScreen> createState() =>
      _SalesmanDashboardScreenState();
}

class _SalesmanDashboardScreenState extends State<SalesmanDashboardScreen> {
  Map<String, dynamic>? dashboard;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      loading = true;
      error = null;
    });
    final response = await Request.sharedInstance.postRequest(
        {'salesman_id': AppUser.sharedInstance.id},
        APIConstant.salesmanDashboard);
    if (!mounted) return;
    if (response.status && response.body is Map) {
      setState(() {
        dashboard = Map<String, dynamic>.from(response.body as Map);
        loading = false;
      });
    } else {
      setState(() {
        loading = false;
        error = response.errorMessage.isEmpty
            ? 'Unable to load your dashboard.'
            : response.errorMessage;
      });
    }
  }

  double numValue(dynamic v) => double.tryParse('$v') ?? 0;
  String money(dynamic v) {
    final n = numValue(v);
    return n >= 100000
        ? '₹${(n / 100000).toStringAsFixed(2)} L'
        : '₹${n.toStringAsFixed(0)}';
  }

  String count(dynamic v) => numValue(v).toStringAsFixed(0);
  String percent(dynamic v) => '${numValue(v).toStringAsFixed(0)}%';

  void _openAddContactSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddContactBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = AppUser.sharedInstance.name.isEmpty
        ? 'Salesman'
        : AppUser.sharedInstance.name;
    final today = dashboard?['today'] is Map
        ? Map<String, dynamic>.from(dashboard!['today'])
        : <String, dynamic>{};
    final month = dashboard?['month'] is Map
        ? Map<String, dynamic>.from(dashboard!['month'])
        : <String, dynamic>{};
    final leads = dashboard?['leads'] is Map
        ? Map<String, dynamic>.from(dashboard!['leads'])
        : <String, dynamic>{};
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');

    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        toolbarHeight: 0,
        elevation: 0,
        backgroundColor: const Color(0xfff5f7fb),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$greeting, $name',
                            style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xff16233b))),
                        const SizedBox(height: 4),
                        Text(
                            AppUser.sharedInstance.location.isEmpty
                                ? 'Your sales performance'
                                : 'Your sales performance · ${AppUser.sharedInstance.location}',
                            style: const TextStyle(
                                color: Color(0xff68758b),
                                fontSize: 13,
                                fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xff16233b).withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'S',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: const Color(0xff1769aa),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _openAddContactSheet(context),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xff1769aa),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xff1769aa).withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.person_add_alt_1,
                            color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '+ Add Contact',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Save Mistri, Contractor, Engineer, Builder, etc.',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
              if (loading)
                const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator())),
              if (error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(children: [
                              Text(error!, textAlign: TextAlign.center),
                              TextButton(
                                  onPressed: loadDashboard,
                                  child: const Text('Retry'))
                            ])))),
              if (!loading && error == null) ...[
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(
                      child: _Metric('Net sales', money(today['net_sales']),
                          Icons.currency_rupee, const Color(0xff1769aa))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Metric(
                          'Orders / invoices',
                          count(today['orders']),
                          Icons.receipt_long_outlined,
                          const Color(0xff169c70)))
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                      child: _Metric(
                          'Incentive earned',
                          money(month['incentive_earned']),
                          Icons.payments_outlined,
                          const Color(0xffd97706))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _Metric(
                          'Customer Assigned',
                          count(today['customer_visits']),
                          Icons.groups_outlined,
                          const Color(0xff7c4dce)))
                ]),
                const SizedBox(height: 16),
                _Card(title: 'Leads', children: [
                  _DataRow('Total leads', count(leads['total']),
                      Icons.groups_outlined),
                  _DataRow('Converted', count(leads['converted']),
                      Icons.check_circle_outline),
                  _DataRow('Not converted', count(leads['not_converted']),
                      Icons.pending_actions_outlined),
                ]),
                const SizedBox(height: 18),
                _Card(title: 'Today', children: [
                  _DataRow('Follow-ups due', count(today['followups_due']),
                      Icons.pending_actions_outlined),
                  _SizeWiseSalesExpansion(
                    totalBoxes: numValue(today['size_wise_sales']),
                    breakdown: today['size_wise_breakdown'],
                  ),
                ]),
                const SizedBox(height: 16),
                _Card(title: 'This month', children: [
                  _DataRow('Net sales', money(month['net_sales']),
                      Icons.currency_rupee),
                  _DataRow(
                      'Target', money(month['target']), Icons.flag_outlined),
                  _DataRow('Target achievement',
                      percent(month['target_achievement']), Icons.trending_up),
                  _DataRow('Orders', count(month['orders']),
                      Icons.shopping_bag_outlined),
                  _DataRow(
                      'Average order value',
                      money(month['average_order_value']),
                      Icons.analytics_outlined),
                  _DataRow('Discount', percent(month['discount_percent']),
                      Icons.percent_outlined),
                  _DataRow(
                      'Outstanding amount',
                      money(month['outstanding_amount']),
                      Icons.account_balance_outlined),
                  _DataRow(
                      'Enquiry-to-order conversion',
                      percent(month['enquiry_conversion']),
                      Icons.swap_horiz_outlined),
                  _DataRow(
                      'Incentive status',
                      '${month['incentive_status'] ?? 'Pending'}',
                      Icons.info_outline)
                ]),
                const SizedBox(height: 16),
                const Text(
                    'Sales and invoice figures are populated after ERP data is synced. Targets and visits are read from the Admin Panel database.',
                    style: TextStyle(fontSize: 12, color: Color(0xff68758b))),
              ],
            ]),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Metric(this.label, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color),
        const SizedBox(height: 8),
        Text(value,
            style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xff16233b))),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Color(0xff68758b)))
      ]));
}

class _Card extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Card({required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style:
                GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...children
      ]));
}

class _DataRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _DataRow(this.label, this.value, this.icon);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Icon(icon, size: 20, color: const Color(0xff1769aa)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: const TextStyle(color: Color(0xff576579))),
        ),
        Text(value,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: Color(0xff16233b)))
      ]));
}

class _SizeWiseSalesExpansion extends StatelessWidget {
  final double totalBoxes;
  final dynamic breakdown;

  const _SizeWiseSalesExpansion(
      {required this.totalBoxes, required this.breakdown});

  String _quantity(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');

  @override
  Widget build(BuildContext context) {
    final rows = breakdown is List
        ? breakdown
            .whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList()
        : <Map<String, dynamic>>[];
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(left: 38, right: 4, bottom: 8),
        leading:
            const Icon(Icons.straighten_outlined, color: Color(0xff1769aa)),
        title: const Text('Size-wise sales',
            style: TextStyle(color: Color(0xff68758b))),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${_quantity(totalBoxes)} boxes',
              style: const TextStyle(
                  fontWeight: FontWeight.w700, color: Color(0xff16233b))),
          const SizedBox(width: 6),
          const Icon(Icons.expand_more),
        ]),
        children: rows.isEmpty
            ? [
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('No size-wise sales recorded today.',
                            style: TextStyle(
                                color: Color(0xff68758b), fontSize: 13))))
              ]
            : rows.map((row) {
                final size = '${row['size'] ?? 'Other products'}';
                final quantity =
                    double.tryParse('${row['quantity'] ?? 0}') ?? 0;
                final unit = '${row['unit'] ?? 'Units'}';
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Expanded(
                        child: Text(size,
                            style: const TextStyle(color: Color(0xff34445d)))),
                    Text('${_quantity(quantity)} $unit',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xff16233b))),
                  ]),
                );
              }).toList(),
      ),
    );
  }
}

class _AddContactBottomSheet extends StatefulWidget {
  const _AddContactBottomSheet();

  @override
  State<_AddContactBottomSheet> createState() => _AddContactBottomSheetState();
}

class _AddContactBottomSheetState extends State<_AddContactBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  static const List<String> _contactTypes = [
    'Mistri',
    'Contractor',
    'Engineer',
    'Builder',
    'Architect',
    'Wholesalers',
  ];

  String? _selectedType;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final payload = {
        'salesman_id': AppUser.sharedInstance.id,
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
        'contact_type': _selectedType,
      };

      final response = await Request.sharedInstance.postRequest(
        payload,
        APIConstant.addSalesmanContact,
      );

      if (!mounted) return;

      if (response.status) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Contact "${_nameController.text.trim()}" added successfully!',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xff169c70),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } else {
        setState(() {
          _submitting = false;
          _errorMessage = response.errorMessage.isNotEmpty
              ? response.errorMessage
              : 'Failed to save contact. Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = 'An error occurred: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final salesmanName = AppUser.sharedInstance.name.isNotEmpty
        ? AppUser.sharedInstance.name
        : 'You';

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag indicator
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
                const SizedBox(height: 14),
                // Header row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xff1769aa).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.person_add_alt_1,
                          color: Color(0xff1769aa), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Add New Contact',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xff16233b),
                            ),
                          ),
                          Text(
                            'Adding as salesman: $salesmanName',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xff68758b),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const Divider(height: 24),
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xfffee2e2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xffef4444)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Color(0xffb91c1c), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                                color: Color(0xffb91c1c), fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // 1. Name
                Text(
                  'Name *',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText: 'Enter contact name',
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    filled: true,
                    fillColor: const Color(0xfff8fafc),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Color(0xff1769aa), width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter contact name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 2. Phone Number
                Text(
                  'Phone Number *',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText: 'Enter contact phone number',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xfff8fafc),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Color(0xff1769aa), width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter phone number';
                    }
                    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                    if (digits.length < 10) {
                      return 'Please enter at least 10 digits';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 3. City
                Text(
                  'City *',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  enabled: !_submitting,
                  decoration: InputDecoration(
                    hintText: 'Enter city',
                    prefixIcon:
                        const Icon(Icons.location_city_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xfff8fafc),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Color(0xff1769aa), width: 1.5),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter city';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // 4. Contact Type
                Text(
                  'Contact Type *',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b),
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    hintText: 'Select contact type',
                    prefixIcon:
                        const Icon(Icons.category_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xfff8fafc),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xffe2e8f0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Color(0xff1769aa), width: 1.5),
                    ),
                  ),
                  items: _contactTypes.map((type) {
                    return DropdownMenuItem<String>(
                      value: type,
                      child: Text(
                        type,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xff16233b),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: _submitting
                      ? null
                      : (val) {
                          setState(() {
                            _selectedType = val;
                          });
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a contact type';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Save Contact button
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1769aa),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Save Contact',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
