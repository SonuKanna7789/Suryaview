import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg        = Color(0xFF0B1F3A);
  static const card      = Color(0xFF13294B);
  static const saffron   = Color(0xFFFF9933);
  static const green     = Color(0xFF138808);
  static const blue      = Color(0xFF1E88E5);
  static const gold      = Color(0xFFFFB300);
  static const whatsapp  = Color(0xFF25D366);
  static const error     = Color(0xFFFF5252);
  static const textPrim  = Colors.white;
  static const textSec   = Color(0xFFB0BEC5);
  static const divider   = Color(0x14FFFFFF);
}

// ── Tier style ────────────────────────────────────────────────────────────────

class _TierStyle {
  final Color color;
  final String label;
  final IconData icon;

  const _TierStyle(this.color, this.label, this.icon);

  static _TierStyle of(String? tier) => switch (tier) {
        'Enterprise' => const _TierStyle(_C.gold,   'Enterprise', Icons.workspace_premium_rounded),
        'Premium'    => const _TierStyle(_C.blue,   'Premium',    Icons.verified_rounded),
        _            => const _TierStyle(_C.textSec,'Basic',      Icons.solar_power_rounded),
      };
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String _rupees(num amount) {
  final n    = amount.round().abs();
  final sign = amount < 0 ? '-' : '';
  if (n < 1000) return '$sign₹$n';
  final s     = n.toString();
  final last3 = s.substring(s.length - 3);
  var   rest  = s.substring(0, s.length - 3);
  final buf   = StringBuffer();
  while (rest.length > 2) {
    buf.write(',${rest.substring(rest.length - 2)}');
    rest = rest.substring(0, rest.length - 2);
  }
  buf.write(',$last3');
  return '$sign₹$rest${buf.toString()}';
}

// ── Screen ────────────────────────────────────────────────────────────────────

class InstallerDetailScreen extends StatefulWidget {
  const InstallerDetailScreen({super.key});

  @override
  State<InstallerDetailScreen> createState() => _InstallerDetailScreenState();
}

class _InstallerDetailScreenState extends State<InstallerDetailScreen> {
  final _notesCtrl = TextEditingController();

  Map<String, dynamic>? _installer;
  bool    _loadingData = true;
  String? _fetchError;

  bool    _booking   = false;
  String? _leadId;           // set on successful booking
  String? _bookError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_installer == null && _fetchError == null) _fetch();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  String get _installerId {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    return args['installerId'] as String;
  }

  Future<void> _fetch() async {
    setState(() { _loadingData = true; _fetchError = null; });
    try {
      final res = await apiService.get(ApiEndpoints.installer(_installerId));
      if (mounted) {
        setState(() {
          _installer   = res.data as Map<String, dynamic>;
          _loadingData = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _fetchError = e.toString(); _loadingData = false; });
    }
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _openWhatsApp() async {
    final number = _installer?['whatsAppNumber'] as String?;
    if (number == null || number.isEmpty) return;
    final digits = number.replaceAll(RegExp(r'\D'), '');
    final e164   = digits.startsWith('91') ? digits : '91$digits';
    final uri    = Uri.parse('https://wa.me/$e164');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _book() async {
    setState(() { _booking = true; _bookError = null; });
    try {
      final res = await apiService.post(
        ApiEndpoints.leads,
        data: {
          'installerId': _installerId,
          'notes': _notesCtrl.text.trim().isEmpty
              ? null
              : _notesCtrl.text.trim(),
        },
      );
      if (mounted) {
        setState(() {
          _leadId  = res.data['leadId'] as String;
          _booking = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _bookError = e.toString(); _booking = false; });
    }
  }

  void _copyLeadId() {
    if (_leadId == null) return;
    Clipboard.setData(ClipboardData(text: _leadId!));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lead ID copied'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _C.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_loadingData) return _loadingScaffold();
    if (_fetchError != null) return _errorScaffold();
    return _contentScaffold();
  }

  Widget _loadingScaffold() {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: AppBar(
          backgroundColor: _C.bg,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white)),
      body: const Center(
          child: CircularProgressIndicator(color: _C.saffron)),
    );
  }

  Widget _errorScaffold() {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: AppBar(
          backgroundColor: _C.bg,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: _C.textSec, size: 48),
            const SizedBox(height: 16),
            Text(_fetchError!,
                style: const TextStyle(color: _C.textSec),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _fetch,
              child: const Text('Retry',
                  style: TextStyle(color: _C.saffron)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contentScaffold() {
    final d = _installer!;
    final tier = _TierStyle.of(d['tier'] as String?);

    return Scaffold(
      backgroundColor: _C.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: _C.bg,
            expandedHeight: 230,
            pinned: true,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroSection(data: d, tier: tier),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _statsRow(d),
                const SizedBox(height: 20),
                _infoCard(d),
                const SizedBox(height: 16),
                _businessCard(d, tier),
                const SizedBox(height: 24),

                // WhatsApp button
                if (d['whatsAppNumber'] != null)
                  _WhatsAppButton(onTap: _openWhatsApp),

                const SizedBox(height: 12),

                // Booking section
                _leadId != null
                    ? _SuccessCard(
                        leadId: _leadId!,
                        companyName: d['companyName'] as String,
                        onCopy: _copyLeadId,
                        onViewLeads: () =>
                            Navigator.pushNamed(context, '/leads'),
                      )
                    : _BookingSection(
                        notesCtrl: _notesCtrl,
                        booking: _booking,
                        error: _bookError,
                        onBook: _book,
                      ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats row ──────────────────────────────────────────────────────────────

  Widget _statsRow(Map<String, dynamic> d) {
    final rating = (d['rating'] as num).toDouble();
    final installs = d['totalInstallations'] as int;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.divider),
      ),
      child: Row(
        children: [
          _StatCell(
            icon: Icons.star_rounded,
            color: _C.gold,
            value: rating == 0 ? 'New' : rating.toStringAsFixed(1),
            label: 'Rating',
          ),
          _VertDivider(),
          _StatCell(
            icon: Icons.solar_power_rounded,
            color: _C.saffron,
            value: '$installs',
            label: 'Installations',
          ),
          _VertDivider(),
          _StatCell(
            icon: Icons.currency_rupee_rounded,
            color: _C.green,
            value: '${_rupees(d['referralFeeMin'] as num)}+',
            label: 'Referral fee',
          ),
        ],
      ),
    );
  }

  // ── Info card ──────────────────────────────────────────────────────────────

  Widget _infoCard(Map<String, dynamic> d) {
    final rows = <_InfoRow>[
      _InfoRow(
        icon: Icons.location_on_rounded,
        color: _C.saffron,
        label: 'Location',
        value: [
          d['city'] as String?,
          d['district'] as String?,
        ].whereType<String>().join(', '),
      ),
      if ((d['address'] as String?).notEmpty != null)
        _InfoRow(
          icon: Icons.home_work_rounded,
          color: _C.textSec,
          label: 'Address',
          value: d['address'] as String,
        ),
      _InfoRow(
        icon: Icons.phone_rounded,
        color: _C.green,
        label: 'Phone',
        value: d['contactPhone'] as String,
      ),
      if ((d['email'] as String?).notEmpty != null)
        _InfoRow(
          icon: Icons.mail_rounded,
          color: _C.blue,
          label: 'Email',
          value: d['email'] as String,
        ),
    ];

    return _CardSection(
      title: 'Contact & Location',
      children: rows
          .map((r) => _InfoTile(row: r))
          .toList(),
    );
  }

  // ── Business card ──────────────────────────────────────────────────────────

  Widget _businessCard(Map<String, dynamic> d, _TierStyle tier) {
    final feeMin = d['referralFeeMin'] as num;
    final feeMax = d['referralFeeMax'] as num;

    return _CardSection(
      title: 'Business Details',
      children: [
        _InfoTile(row: _InfoRow(
          icon: tier.icon,
          color: tier.color,
          label: 'Partner tier',
          value: tier.label,
        )),
        _InfoTile(row: _InfoRow(
          icon: Icons.currency_rupee_rounded,
          color: _C.green,
          label: 'Referral fee range',
          value: '${_rupees(feeMin)} – ${_rupees(feeMax)}',
        )),
        _InfoTile(row: _InfoRow(
          icon: Icons.calendar_today_rounded,
          color: _C.textSec,
          label: 'Member since',
          value: _memberSince(d['createdAt'] as String?),
        )),
      ],
    );
  }

  String _memberSince(String? isoDate) {
    if (isoDate == null) return '—';
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return '—';
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec',
    ];
    return '${months[dt.month - 1]} ${dt.year}';
  }
}

// ── Extension ─────────────────────────────────────────────────────────────────

extension _NullIfEmpty on String? {
  String? get notEmpty => (this != null && this!.isNotEmpty) ? this : null;
}

// ── Hero section ──────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final Map<String, dynamic> data;
  final _TierStyle tier;

  const _HeroSection({required this.data, required this.tier});

  @override
  Widget build(BuildContext context) {
    final isFeatured = data['isFeatured'] as bool? ?? false;
    final isVerified = data['isVerified'] as bool? ?? false;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _C.card,
            _C.bg,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Logo
          _LogoAvatar(
            logoUrl: data['logoUrl'] as String?,
            isFeatured: isFeatured,
            size: 80,
          ),
          const SizedBox(width: 18),
          // Name + badges
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  data['companyName'] as String,
                  style: const TextStyle(
                    color: _C.textPrim,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    // Tier badge
                    _Badge(
                      label: tier.label,
                      color: tier.color,
                      icon: tier.icon,
                    ),
                    // Verified badge
                    if (isVerified)
                      const _Badge(
                        label: 'Verified',
                        color: _C.blue,
                        icon: Icons.verified_rounded,
                      ),
                    // Featured badge
                    if (isFeatured)
                      const _Badge(
                        label: 'Featured',
                        color: _C.gold,
                        icon: Icons.star_rounded,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Logo avatar ───────────────────────────────────────────────────────────────

class _LogoAvatar extends StatelessWidget {
  final String? logoUrl;
  final bool isFeatured;
  final double size;

  const _LogoAvatar(
      {required this.logoUrl,
      required this.isFeatured,
      required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFeatured
            ? _C.gold.withOpacity(0.15)
            : _C.saffron.withOpacity(0.12),
        border: Border.all(
          color: isFeatured
              ? _C.gold.withOpacity(0.5)
              : _C.saffron.withOpacity(0.3),
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl != null
          ? Image.network(logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _icon())
          : _icon(),
    );
  }

  Widget _icon() => Icon(
        Icons.solar_power_rounded,
        color: _C.saffron,
        size: size * 0.44,
      );
}

// ── Badge ─────────────────────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _Badge(
      {required this.label, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ── Stat cell ─────────────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatCell(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: _C.textPrim,
                  fontWeight: FontWeight.bold,
                  fontSize: 15)),
          const SizedBox(height: 2),
          Text(label,
              style:
                  const TextStyle(color: _C.textSec, fontSize: 11)),
        ],
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 44, color: _C.divider);
}

// ── Info row model ────────────────────────────────────────────────────────────

class _InfoRow {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});
}

// ── Card section ──────────────────────────────────────────────────────────────

class _CardSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _CardSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 10),
          child: Text(title,
              style: const TextStyle(
                  color: _C.textSec,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5)),
        ),
        Container(
          decoration: BoxDecoration(
            color: _C.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _C.divider),
          ),
          child: Column(
            children: children
                .expand((w) => [
                      w,
                      if (w != children.last)
                        const Divider(
                            color: _C.divider, height: 1, indent: 52),
                    ])
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── Info tile ─────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  final _InfoRow row;

  const _InfoTile({required this.row});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: row.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(row.icon, color: row.color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.label,
                    style: const TextStyle(
                        color: _C.textSec, fontSize: 11)),
                const SizedBox(height: 3),
                Text(row.value,
                    style: const TextStyle(
                        color: _C.textPrim,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── WhatsApp button ───────────────────────────────────────────────────────────

class _WhatsAppButton extends StatelessWidget {
  final VoidCallback onTap;

  const _WhatsAppButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.chat_rounded, size: 20),
        label: const Text('Chat on WhatsApp',
            style:
                TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        style: OutlinedButton.styleFrom(
          foregroundColor: _C.whatsapp,
          side: BorderSide(color: _C.whatsapp.withOpacity(0.6), width: 1.5),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

// ── Booking section ───────────────────────────────────────────────────────────

class _BookingSection extends StatelessWidget {
  final TextEditingController notesCtrl;
  final bool booking;
  final String? error;
  final VoidCallback onBook;

  const _BookingSection({
    required this.notesCtrl,
    required this.booking,
    required this.error,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 10),
          child: Text('Book This Installer',
              style: TextStyle(
                  color: _C.textSec,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5)),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _C.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _C.divider),
          ),
          child: Column(
            children: [
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                style: const TextStyle(color: _C.textPrim, fontSize: 14),
                decoration: InputDecoration(
                  hintText:
                      'Any special requirements or questions? (optional)',
                  hintStyle: TextStyle(
                      color: _C.textSec.withOpacity(0.6), fontSize: 13),
                  filled: true,
                  fillColor: _C.bg,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: _C.saffron, width: 1.5),
                  ),
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: _C.error, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(error!,
                          style: const TextStyle(
                              color: _C.error, fontSize: 13)),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: booking ? null : onBook,
                  icon: booking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.black54))
                      : const Icon(Icons.calendar_today_rounded,
                          size: 18),
                  label: Text(
                    booking ? 'Booking...' : 'Book This Installer',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.saffron,
                    foregroundColor: Colors.black,
                    disabledBackgroundColor:
                        _C.saffron.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Success card ──────────────────────────────────────────────────────────────

class _SuccessCard extends StatelessWidget {
  final String leadId;
  final String companyName;
  final VoidCallback onCopy;
  final VoidCallback onViewLeads;

  const _SuccessCard({
    required this.leadId,
    required this.companyName,
    required this.onCopy,
    required this.onViewLeads,
  });

  @override
  Widget build(BuildContext context) {
    // Show only first 8 chars of the UUID for readability
    final shortId = leadId.split('-').first.toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _C.green.withOpacity(0.18),
            _C.green.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.green.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          // Checkmark
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _C.green.withOpacity(0.18),
              border: Border.all(
                  color: _C.green.withOpacity(0.4), width: 1.5),
            ),
            child: const Icon(Icons.check_rounded,
                color: _C.green, size: 32),
          ),
          const SizedBox(height: 16),

          const Text(
            'Booking Confirmed!',
            style: TextStyle(
                color: _C.textPrim,
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '$companyName will contact you shortly.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _C.textSec, fontSize: 14),
          ),
          const SizedBox(height: 20),

          // Lead ID
          GestureDetector(
            onTap: onCopy,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _C.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: _C.green.withOpacity(0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lead ID',
                          style: TextStyle(
                              color: _C.textSec, fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        shortId,
                        style: const TextStyle(
                            color: _C.textPrim,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        leadId,
                        style: TextStyle(
                            color: _C.textSec.withOpacity(0.6),
                            fontSize: 10),
                      ),
                    ],
                  ),
                  Icon(Icons.copy_rounded,
                      color: _C.green.withOpacity(0.7), size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // View leads button
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: onViewLeads,
              icon: const Icon(Icons.assignment_rounded, size: 18),
              label: const Text('View My Leads',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: _C.green,
                side: BorderSide(color: _C.green.withOpacity(0.5)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
