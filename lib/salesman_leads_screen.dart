import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'model/user.dart';
import 'model/visitor.dart';

class SalesmanLeadsScreen extends StatefulWidget {
  const SalesmanLeadsScreen({super.key});

  @override
  State<SalesmanLeadsScreen> createState() => _SalesmanLeadsScreenState();
}

class _SalesmanLeadsScreenState extends State<SalesmanLeadsScreen> {
  List<VisitorItem> _leads = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadLeads();
  }

  Future<void> _loadLeads() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final leads = await VisitorService.fetchVisitors(
      salesmanId: AppUser.sharedInstance.id,
    );
    if (!mounted) return;
    setState(() {
      _leads = leads;
      _loading = false;
    });
  }

  Future<void> _logFollowUp(VisitorItem lead) async {
    DateTime date = DateTime.now();
    final noteController = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add follow-up'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Date completed'),
              subtitle: Text(_displayDate(date.toIso8601String())),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setDialogState(() => date = picked);
              },
            ),
            TextField(
              controller: noteController,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Follow-up details (optional)',
                hintText: 'What was discussed?',
              ),
            ),
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) {
      noteController.dispose();
      return;
    }
    final response = await VisitorService.addFollowUp(
      visitorId: lead.id,
      actorId: AppUser.sharedInstance.id,
      actorRole: 'salesman',
      followUpDate:
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      note: noteController.text.trim(),
    );
    noteController.dispose();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(response.status ? 'Follow-up saved' : response.errorMessage),
    ));
    if (response.status) await _loadLeads();
  }

  String _displayDate(String value) {
    if (value.length >= 10) {
      final date = value.substring(0, 10).split('-');
      if (date.length == 3) return '${date[2]}/${date[1]}/${date[0]}';
    }
    return value;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xfff5f7fb),
        appBar: AppBar(
          title: Text('Lead details',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xff16233b),
          elevation: 0,
        ),
        body: RefreshIndicator(
          onRefresh: _loadLeads,
          child: _loading
              ? ListView(children: [
                  const SizedBox(height: 250),
                  const Center(child: CircularProgressIndicator())
                ])
              : _error != null
                  ? ListView(children: [
                      Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(children: [
                            Text(_error!),
                            TextButton(
                                onPressed: _loadLeads,
                                child: const Text('Retry'))
                          ]))
                    ])
                  : _leads.isEmpty
                      ? ListView(children: [
                          Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 120, horizontal: 30),
                              child: Column(children: [
                                const Icon(Icons.person_search_outlined,
                                    size: 56, color: Color(0xff8a96a8)),
                                const SizedBox(height: 12),
                                Text('No leads assigned yet',
                                    style: GoogleFonts.poppins(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                const Text(
                                    'Leads shared by reception will appear here.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Color(0xff68758b)))
                              ]))
                        ])
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _leads.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              _leadCard(_leads[index]),
                        ),
        ),
      );

  Widget _leadCard(VisitorItem lead) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0c16233b), blurRadius: 12, offset: Offset(0, 3))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(lead.visitorName,
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xff16233b)))),
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: lead.isConverted
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8)),
                child: Text(lead.isConverted ? 'Converted' : 'Open lead',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: lead.isConverted
                            ? Colors.green.shade800
                            : Colors.orange.shade900))),
          ]),
          const SizedBox(height: 8),
          _detail(Icons.phone_outlined, lead.contact),
          _detail(Icons.calendar_today_outlined,
              'Lead date: ${_displayDate(lead.createdAt)}'),
          if ((lead.reason ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 7),
            Text('Reason',
                style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff68758b))),
            Text(lead.reason!,
                style: const TextStyle(color: Color(0xff34445d))),
          ],
          if (lead.followUps.isNotEmpty) ...[
            const Divider(height: 22),
            Text('Follow-ups',
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xff16233b))),
            const SizedBox(height: 4),
            ...lead.followUps.map((followUp) {
              final date = _displayDate('${followUp['follow_up_date'] ?? ''}');
              final note = '${followUp['note'] ?? ''}'.trim();
              final by = '${followUp['created_by_name'] ?? ''}'.trim();
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          size: 16, color: Color(0xff1769aa)),
                      const SizedBox(width: 7),
                      Expanded(
                          child: Text(
                              '$date${note.isEmpty ? '' : ' · $note'}${by.isEmpty ? '' : '\nBy $by'}',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xff34445d)))),
                    ]),
              );
            }),
          ],
          if (!lead.isConverted) ...[
            const SizedBox(height: 10),
            Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                    onPressed: () => _logFollowUp(lead),
                    icon: const Icon(Icons.add_task_outlined, size: 17),
                    label: const Text('Add follow-up'))),
          ],
        ]),
      );

  Widget _detail(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Icon(icon, size: 15, color: const Color(0xff68758b)),
          const SizedBox(width: 7),
          Expanded(
              child:
                  Text(text, style: const TextStyle(color: Color(0xff34445d))))
        ]),
      );
}
