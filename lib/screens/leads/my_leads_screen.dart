import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';

// ── Data models ───────────────────────────────────────────────────────────────

class _Milestone {
  final String title;
  final String status;

  const _Milestone({required this.title, required this.status});

  factory _Milestone.fromJson(Map<String, dynamic> j) => _Milestone(
        title: j['title'] as String,
        status: j['status'] as String,
      );

  bool get isCompleted => status == 'Completed';
  bool get isInProgress => status == 'InProgress';
}

class _Lead {
  final String id;
  final String installerName;
  final String installerCity;
  final String status;
  final DateTime createdAt;
  final List<_Milestone> milestones;

  const _Lead({
    required this.id,
    required this.installerName,
    required this.installerCity,
    required this.status,
    required this.createdAt,
    required this.milestones,
  });

  factory _Lead.fromJson(Map<String, dynamic> j) {
    final installer = j['installer'] as Map<String, dynamic>?;
    final milestones = (j['milestones'] as List? ?? [])
        .map((m) => _Milestone.fromJson(m as Map<String, dynamic>))
        .toList();
    return _Lead(
      id: j['id'] as String,
      installerName:
          installer?['companyName'] as String? ?? 'Unknown Installer',
      installerCity: installer?['city'] as String? ?? '',
      status: j['status'] as String,
      createdAt: DateTime.parse(j['createdAt'] as String),
      milestones: milestones,
    );
  }
}

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg      = Color(0xFF0B1F3A);
  static const card    = Color(0xFF13294B);
  static const saffron = Color(0xFFFF9933);
  static const green   = Color(0xFF138808);
  static const blue    = Color(0xFF1E88E5);
  static const error   = Color(0xFFFF5252);
  static const textPrim = Colors.white;
  static const textSec  = Color(0xFFB0BEC5);
  static const divider  = Color(0x14FFFFFF);
}

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String title;
  final String empty;
  final String emptyDesc;
  final String emptyBtn;
  final String errorRetry;
  final String progress;

  const _S({
    required this.title,
    required this.empty,
    required this.emptyDesc,
    required this.emptyBtn,
    required this.errorRetry,
    required this.progress,
  });

  static const en = _S(
    title: 'My Bookings',
    empty: 'No bookings yet',
    emptyDesc: 'Browse local installers and book one to get started.',
    emptyBtn: 'Browse Installers',
    errorRetry: 'Tap to retry',
    progress: 'Installation progress',
  );

  static const te = _S(
    title: 'నా బుకింగ్‌లు',
    empty: 'ఇంకా బుకింగ్‌లు లేవు',
    emptyDesc: 'స్థానిక ఇన్‌స్టాలర్లను బ్రౌజ్ చేసి ఒకరిని బుక్ చేయండి.',
    emptyBtn: 'ఇన్‌స్టాలర్లను వెతకండి',
    errorRetry: 'మళ్ళీ ప్రయత్నించండి',
    progress: 'ఇన్‌స్టాలేషన్ పురోగతి',
  );
}

// ── Screen ────────────────────────────────────────────────────────────────────

class MyLeadsScreen extends StatefulWidget {
  const MyLeadsScreen({super.key});

  @override
  State<MyLeadsScreen> createState() => _MyLeadsScreenState();
}

class _MyLeadsScreenState extends State<MyLeadsScreen> {
  List<_Lead> _leads  = [];
  bool        _loading = true;
  String?     _error;
  bool        _telugu  = false;

  _S get s => _telugu ? _S.te : _S.en;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res  = await apiService.get(ApiEndpoints.leads);
      final list = (res.data as List)
          .map((e) => _Lead.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() { _leads = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: AppBar(
        backgroundColor: _C.bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(s.title,
            style: const TextStyle(
                color: _C.textPrim, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _telugu = !_telugu),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _C.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _C.saffron.withValues(alpha: 0.4)),
                ),
                child: Text(
                  _telugu ? 'EN' : 'తె',
                  style: const TextStyle(
                      color: _C.saffron,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _C.saffron));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: _C.textSec, size: 48),
              const SizedBox(height: 16),
              Text(_error!,
                  style: const TextStyle(color: _C.textSec, fontSize: 14),
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _fetch,
                child: Text(s.errorRetry,
                    style: const TextStyle(color: _C.saffron)),
              ),
            ],
          ),
        ),
      );
    }
    if (_leads.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _C.saffron.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.assignment_outlined,
                    color: _C.saffron, size: 40),
              ),
              const SizedBox(height: 20),
              Text(s.empty,
                  style: const TextStyle(
                      color: _C.textPrim,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(s.emptyDesc,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: _C.textSec, fontSize: 14, height: 1.5)),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/installers'),
                  icon: const Icon(Icons.solar_power_rounded, size: 18),
                  label: Text(s.emptyBtn,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.saffron,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetch,
      color: _C.saffron,
      backgroundColor: _C.card,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _leads.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) =>
            _LeadCard(lead: _leads[i], strings: s),
      ),
    );
  }
}

// ── Lead card ─────────────────────────────────────────────────────────────────

class _LeadCard extends StatefulWidget {
  final _Lead lead;
  final _S strings;

  const _LeadCard({required this.lead, required this.strings});

  @override
  State<_LeadCard> createState() => _LeadCardState();
}

class _LeadCardState extends State<_LeadCard> {
  bool _expanded = false;

  ({Color color, String label}) _statusStyle(String status) =>
      switch (status) {
        'Contacted' => (color: _C.blue, label: 'Contacted'),
        'Converted' => (color: _C.green, label: 'Converted'),
        'Lost'      => (color: _C.error, label: 'Lost'),
        _           => (color: _C.saffron, label: 'New'),
      };

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final lead        = widget.lead;
    final s           = widget.strings;
    final statusStyle = _statusStyle(lead.status);

    return Container(
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.divider),
      ),
      child: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Installer avatar
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _C.saffron.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: _C.saffron.withValues(alpha: 0.3), width: 1.5),
                  ),
                  child: const Icon(Icons.solar_power_rounded,
                      color: _C.saffron, size: 26),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lead.installerName,
                          style: const TextStyle(
                              color: _C.textPrim,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      if (lead.installerCity.isNotEmpty)
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded,
                                color: _C.textSec, size: 12),
                            const SizedBox(width: 3),
                            Text(lead.installerCity,
                                style: const TextStyle(
                                    color: _C.textSec, fontSize: 12)),
                          ],
                        ),
                      const SizedBox(height: 8),
                      // Status chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusStyle.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: statusStyle.color.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          statusStyle.label,
                          style: TextStyle(
                              color: statusStyle.color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),

                // Date + expand toggle
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatDate(lead.createdAt),
                      style: const TextStyle(
                          color: _C.textSec, fontSize: 11),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _expanded = !_expanded),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _C.bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _C.divider),
                        ),
                        child: Icon(
                          _expanded
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          color: _C.textSec,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Milestone stepper (expandable) ────────────────────────────────
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: lead.milestones.isEmpty
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(color: _C.divider, height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.progress,
                              style: const TextStyle(
                                  color: _C.textSec,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5),
                            ),
                            const SizedBox(height: 14),
                            _MilestoneStepper(
                                milestones: lead.milestones),
                          ],
                        ),
                      ),
                    ],
                  ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

// ── Milestone stepper ─────────────────────────────────────────────────────────

class _MilestoneStepper extends StatelessWidget {
  final List<_Milestone> milestones;

  const _MilestoneStepper({required this.milestones});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        milestones.length,
        (i) => _MilestoneStep(
          milestone: milestones[i],
          isLast: i == milestones.length - 1,
        ),
      ),
    );
  }
}

class _MilestoneStep extends StatelessWidget {
  final _Milestone milestone;
  final bool isLast;

  const _MilestoneStep(
      {required this.milestone, required this.isLast});

  Color get _dotColor {
    if (milestone.isCompleted) return _C.green;
    if (milestone.isInProgress) return _C.saffron;
    return _C.textSec;
  }

  IconData get _dotIcon {
    if (milestone.isCompleted) return Icons.check_rounded;
    if (milestone.isInProgress) return Icons.radio_button_checked_rounded;
    return Icons.radio_button_unchecked_rounded;
  }

  String get _statusLabel {
    if (milestone.isCompleted) return 'Done';
    if (milestone.isInProgress) return 'In Progress';
    return 'Pending';
  }

  @override
  Widget build(BuildContext context) {
    final active = milestone.isCompleted || milestone.isInProgress;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Dot + connecting line
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _dotColor.withValues(alpha: active ? 0.15 : 0.06),
                  border: Border.all(
                    color: _dotColor.withValues(alpha: active ? 1.0 : 0.35),
                    width: milestone.isInProgress ? 2 : 1.5,
                  ),
                ),
                child: Icon(_dotIcon, color: _dotColor, size: 14),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 34,
                  color: milestone.isCompleted
                      ? _C.green.withValues(alpha: 0.4)
                      : _C.divider,
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),

        // Title + status label
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    milestone.title,
                    style: TextStyle(
                      color: active ? _C.textPrim : _C.textSec,
                      fontSize: 14,
                      fontWeight: milestone.isInProgress
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _statusLabel,
                  style: TextStyle(
                      color: _dotColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
