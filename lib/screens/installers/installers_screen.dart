import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';

// ── Data model ────────────────────────────────────────────────────────────────

class _Installer {
  final String  id;
  final String  companyName;
  final String  city;
  final String  district;
  final String? logoUrl;
  final String? whatsAppNumber;
  final double  rating;
  final int     totalInstallations;
  final String  tier;  // "Basic" | "Premium" | "Enterprise"
  final bool    isVerified;
  final bool    isFeatured;

  const _Installer({
    required this.id,
    required this.companyName,
    required this.city,
    required this.district,
    this.logoUrl,
    this.whatsAppNumber,
    required this.rating,
    required this.totalInstallations,
    required this.tier,
    required this.isVerified,
    required this.isFeatured,
  });

  factory _Installer.fromJson(Map<String, dynamic> j) => _Installer(
        id:                 j['id']                 as String,
        companyName:        j['companyName']         as String,
        city:               j['city']               as String,
        district:           j['district']           as String,
        logoUrl:            j['logoUrl']             as String?,
        whatsAppNumber:     j['whatsAppNumber']      as String?,
        rating:             (j['rating']             as num).toDouble(),
        totalInstallations: j['totalInstallations']  as int,
        tier:               j['tier']               as String,
        isVerified:         j['isVerified']          as bool,
        isFeatured:         j['isFeatured']          as bool,
      );
}

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg       = Color(0xFF0B1F3A);
  static const card     = Color(0xFF13294B);
  static const saffron  = Color(0xFFFF9933);
  static const green    = Color(0xFF138808);
  static const blue     = Color(0xFF1E88E5);
  static const gold     = Color(0xFFFFB300);
  static const error    = Color(0xFFFF5252);
  static const textPrim = Colors.white;
  static const textSec  = Color(0xFFB0BEC5);
  static const divider  = Color(0x14FFFFFF);
}

// ── Tier metadata ─────────────────────────────────────────────────────────────

class _TierStyle {
  final Color color;
  final String label;

  const _TierStyle(this.color, this.label);

  static _TierStyle of(String tier) => switch (tier) {
        'Enterprise' => const _TierStyle(_C.gold,  'Enterprise'),
        'Premium'    => const _TierStyle(_C.blue,  'Premium'),
        _            => const _TierStyle(_C.textSec, 'Basic'),
      };
}

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String title;
  final String searchHint;
  final String allCities;
  final String featured;
  final String allInstallers;
  final String installations;
  final String whatsApp;
  final String book;
  final String noResults;
  final String errorRetry;
  final String bookTitle;
  final String bookSub;
  final String notesHint;
  final String confirmBook;
  final String bookSuccess;
  final String verified;
  final String newInstaller;

  const _S({
    required this.title,
    required this.searchHint,
    required this.allCities,
    required this.featured,
    required this.allInstallers,
    required this.installations,
    required this.whatsApp,
    required this.book,
    required this.noResults,
    required this.errorRetry,
    required this.bookTitle,
    required this.bookSub,
    required this.notesHint,
    required this.confirmBook,
    required this.bookSuccess,
    required this.verified,
    required this.newInstaller,
  });

  static const en = _S(
    title: 'Solar Installers',
    searchHint: 'Search by name or city...',
    allCities: 'All cities',
    featured: '⭐ Featured Partners',
    allInstallers: 'All Installers',
    installations: 'installations',
    whatsApp: 'WhatsApp',
    book: 'Book',
    noResults: 'No installers found',
    errorRetry: 'Tap to retry',
    bookTitle: 'Confirm Booking',
    bookSub: 'We will connect you with this installer',
    notesHint: 'Any notes? (optional)',
    confirmBook: 'Confirm Booking',
    bookSuccess: 'Booking confirmed! Installer will contact you shortly.',
    verified: 'Verified',
    newInstaller: 'New',
  );

  static const te = _S(
    title: 'సోలార్ ఇన్‌స్టాలర్లు',
    searchHint: 'పేరు లేదా నగరంతో వెతకండి...',
    allCities: 'అన్ని నగరాలు',
    featured: '⭐ ఫీచర్డ్ భాగస్వాములు',
    allInstallers: 'అన్ని ఇన్‌స్టాలర్లు',
    installations: 'ఇన్‌స్టాలేషన్లు',
    whatsApp: 'వాట్సాప్',
    book: 'బుక్',
    noResults: 'ఇన్‌స్టాలర్లు కనుగొనబడలేదు',
    errorRetry: 'మళ్ళీ ప్రయత్నించండి',
    bookTitle: 'బుకింగ్ నిర్ధారించండి',
    bookSub: 'మేము మిమ్మల్ని ఈ ఇన్‌స్టాలర్‌తో కనెక్ట్ చేస్తాము',
    notesHint: 'గమనికలు? (ఐచ్ఛికం)',
    confirmBook: 'బుకింగ్ నిర్ధారించండి',
    bookSuccess: 'బుకింగ్ నిర్ధారించబడింది! ఇన్‌స్టాలర్ మీకు త్వరలో సంప్రదిస్తారు.',
    verified: 'ధృవీకరించబడింది',
    newInstaller: 'కొత్త',
  );
}

// ── Screen ────────────────────────────────────────────────────────────────────

class InstallersScreen extends StatefulWidget {
  final bool telugu;
  const InstallersScreen({super.key, this.telugu = false});

  @override
  State<InstallersScreen> createState() => _InstallersScreenState();
}

class _InstallersScreenState extends State<InstallersScreen> {
  final _searchCtrl = TextEditingController();

  List<_Installer> _all        = [];
  bool             _loading    = true;
  String?          _error;
  String           _cityFilter = '';   // '' means All
  String           _query      = '';
  bool             _searchOpen = false;
  late bool        _telugu;

  _S get s => _telugu ? _S.te : _S.en;

  @override
  void initState() {
    super.initState();
    _telugu = widget.telugu;
    _fetch();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await apiService.get(ApiEndpoints.installers);
      final list = (res.data as List)
          .map((e) => _Installer.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() { _all = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  // ── Derived lists ──────────────────────────────────────────────────────────

  List<String> get _cities {
    final c = _all.map((i) => i.city).toSet().toList()..sort();
    return c;
  }

  List<_Installer> get _filtered {
    return _all.where((i) {
      final matchCity  = _cityFilter.isEmpty || i.city == _cityFilter;
      final q          = _query.toLowerCase();
      final matchQuery = q.isEmpty ||
          i.companyName.toLowerCase().contains(q) ||
          i.city.toLowerCase().contains(q);
      return matchCity && matchQuery;
    }).toList();
  }

  List<_Installer> get _featured  => _filtered.where((i) => i.isFeatured).toList();
  List<_Installer> get _regular   => _filtered.where((i) => !i.isFeatured).toList();

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _openWhatsApp(String? number) async {
    if (number == null || number.isEmpty) return;
    final digits = number.replaceAll(RegExp(r'\D'), '');
    final e164   = digits.startsWith('91') ? digits : '91$digits';
    final uri    = Uri.parse('https://wa.me/$e164');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showBookingSheet(_Installer installer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _C.card,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _BookingSheet(
        installer: installer,
        strings: s,
        onBooked: (msg) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(
                content: Text(msg),
                backgroundColor: _C.green,
                behavior: SnackBarBehavior.floating,
              ));
        },
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: _appBar(),
      body: _body(),
    );
  }

  AppBar _appBar() {
    return AppBar(
      backgroundColor: _C.bg,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(s.title,
          style: const TextStyle(
              color: _C.textPrim, fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          icon: Icon(
            _searchOpen ? Icons.search_off_rounded : Icons.search_rounded,
            color: _C.textSec,
          ),
          onPressed: () => setState(() {
            _searchOpen = !_searchOpen;
            if (!_searchOpen) {
              _searchCtrl.clear();
              _query = '';
            }
          }),
        ),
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
                border: Border.all(color: _C.saffron.withOpacity(0.4)),
              ),
              child: Text(_telugu ? 'EN' : 'తె',
                  style: const TextStyle(
                      color: _C.saffron,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _C.saffron));
    }
    if (_error != null) {
      return Center(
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
                    style: const TextStyle(color: _C.saffron))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetch,
      color: _C.saffron,
      backgroundColor: _C.card,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Search bar
          if (_searchOpen)
            SliverToBoxAdapter(child: _searchBar()),

          // City filter
          SliverToBoxAdapter(child: _cityChips()),

          // Content
          if (_filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.search_off_rounded,
                        color: _C.textSec, size: 48),
                    const SizedBox(height: 12),
                    Text(s.noResults,
                        style: const TextStyle(
                            color: _C.textSec, fontSize: 16)),
                  ],
                ),
              ),
            )
          else ...[
            if (_featured.isNotEmpty) ...[
              SliverToBoxAdapter(child: _sectionHeader(s.featured)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _InstallerCard(
                      installer: _featured[i],
                      strings: s,
                      featured: true,
                      onWhatsApp: () =>
                          _openWhatsApp(_featured[i].whatsAppNumber),
                      onBook: () => _showBookingSheet(_featured[i]),
                    ),
                    childCount: _featured.length,
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
                child: _sectionHeader(
                    _featured.isEmpty ? s.title : s.allInstallers)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _InstallerCard(
                    installer: _regular[i],
                    strings: s,
                    featured: false,
                    onWhatsApp: () =>
                        _openWhatsApp(_regular[i].whatsAppNumber),
                    onBook: () => _showBookingSheet(_regular[i]),
                  ),
                  childCount: _regular.length,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchCtrl,
        autofocus: true,
        style: const TextStyle(color: _C.textPrim),
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: s.searchHint,
          hintStyle: const TextStyle(color: _C.textSec),
          prefixIcon: const Icon(Icons.search_rounded,
              color: _C.textSec, size: 20),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: _C.textSec, size: 18),
                  onPressed: () => setState(() {
                    _searchCtrl.clear();
                    _query = '';
                  }),
                )
              : null,
          filled: true,
          fillColor: _C.card,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: _C.saffron, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _cityChips() {
    final cities = _cities;
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _CityChip(
            label: s.allCities,
            selected: _cityFilter.isEmpty,
            onTap: () => setState(() => _cityFilter = ''),
          ),
          for (final city in cities)
            _CityChip(
              label: city,
              selected: _cityFilter == city,
              onTap: () => setState(() =>
                  _cityFilter = _cityFilter == city ? '' : city),
            ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Text(text,
          style: const TextStyle(
              color: _C.textPrim,
              fontSize: 17,
              fontWeight: FontWeight.bold)),
    );
  }
}

// ── City chip ─────────────────────────────────────────────────────────────────

class _CityChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CityChip(
      {required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(right: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? _C.saffron.withOpacity(0.15)
              : _C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? _C.saffron
                : Colors.white.withOpacity(0.1),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? _C.saffron : _C.textSec,
                fontWeight: selected
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 13)),
      ),
    );
  }
}

// ── Installer card ────────────────────────────────────────────────────────────

class _InstallerCard extends StatelessWidget {
  final _Installer installer;
  final _S strings;
  final bool featured;
  final VoidCallback onWhatsApp;
  final VoidCallback onBook;

  const _InstallerCard({
    required this.installer,
    required this.strings,
    required this.featured,
    required this.onWhatsApp,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final tier = _TierStyle.of(installer.tier);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        '/installer-detail',
        arguments: {'installerId': installer.id},
      ),
      child: Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: featured
            ? _C.gold.withOpacity(0.05)
            : _C.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: featured
              ? _C.gold.withOpacity(0.55)
              : _C.divider,
          width: featured ? 1.5 : 1,
        ),
        boxShadow: featured
            ? [
                BoxShadow(
                  color: _C.gold.withOpacity(0.1),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Avatar(installer: installer, featured: featured),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Company name + verified
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              installer.companyName,
                              style: const TextStyle(
                                  color: _C.textPrim,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (installer.isVerified)
                            const Icon(Icons.verified_rounded,
                                color: _C.blue, size: 18),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // City + district
                      Row(
                        children: [
                          const Icon(Icons.location_on_rounded,
                              color: _C.textSec, size: 13),
                          const SizedBox(width: 3),
                          Text(
                            '${installer.city}, ${installer.district}',
                            style: const TextStyle(
                                color: _C.textSec, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Tier + rating
                      Row(
                        children: [
                          _TierBadge(tier: tier),
                          const SizedBox(width: 10),
                          _RatingChip(
                              rating: installer.rating,
                              strings: strings),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ── Installations count ────────────────────────────────────────
            if (installer.totalInstallations > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.solar_power_rounded,
                      color: _C.textSec, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    '${installer.totalInstallations} ${strings.installations}',
                    style: const TextStyle(
                        color: _C.textSec, fontSize: 13),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),
            Divider(color: _C.divider, height: 1),
            const SizedBox(height: 12),

            // ── Action buttons ─────────────────────────────────────────────
            Row(
              children: [
                // WhatsApp button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: installer.whatsAppNumber != null
                        ? onWhatsApp
                        : null,
                    icon: const Icon(Icons.chat_rounded, size: 16),
                    label: Text(strings.whatsApp,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF25D366),
                      side: BorderSide(
                        color: installer.whatsAppNumber != null
                            ? const Color(0xFF25D366).withOpacity(0.6)
                            : _C.divider,
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding:
                          const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Book button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onBook,
                    icon: const Icon(Icons.calendar_today_rounded,
                        size: 16),
                    label: Text(strings.book,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          featured ? _C.gold : _C.saffron,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      padding:
                          const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),   // Container (child of GestureDetector)
    );   // GestureDetector
  }
} // _InstallerCard

// ── Avatar ────────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final _Installer installer;
  final bool featured;

  const _Avatar({required this.installer, required this.featured});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: featured
            ? _C.gold.withOpacity(0.15)
            : _C.saffron.withOpacity(0.12),
        border: Border.all(
          color: featured
              ? _C.gold.withOpacity(0.4)
              : _C.saffron.withOpacity(0.25),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: installer.logoUrl != null
          ? Image.network(installer.logoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackIcon(featured))
          : _fallbackIcon(featured),
    );
  }

  Widget _fallbackIcon(bool featured) => Icon(
        Icons.solar_power_rounded,
        color: featured ? _C.gold : _C.saffron,
        size: 28,
      );
}

// ── Tier badge ────────────────────────────────────────────────────────────────

class _TierBadge extends StatelessWidget {
  final _TierStyle tier;
  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tier.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tier.color.withOpacity(0.35)),
      ),
      child: Text(tier.label,
          style: TextStyle(
              color: tier.color,
              fontSize: 11,
              fontWeight: FontWeight.bold)),
    );
  }
}

// ── Rating chip ───────────────────────────────────────────────────────────────

class _RatingChip extends StatelessWidget {
  final double rating;
  final _S strings;

  const _RatingChip({required this.rating, required this.strings});

  @override
  Widget build(BuildContext context) {
    if (rating == 0) {
      return Text(strings.newInstaller,
          style: const TextStyle(color: _C.textSec, fontSize: 12));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: _C.gold, size: 14),
        const SizedBox(width: 3),
        Text(rating.toStringAsFixed(1),
            style: const TextStyle(
                color: _C.textPrim,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ── Booking bottom sheet ──────────────────────────────────────────────────────

class _BookingSheet extends StatefulWidget {
  final _Installer installer;
  final _S strings;
  final void Function(String msg) onBooked;

  const _BookingSheet({
    required this.installer,
    required this.strings,
    required this.onBooked,
  });

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  final _notesCtrl = TextEditingController();
  bool   _loading  = false;
  String? _error;

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() { _loading = true; _error = null; });
    try {
      await apiService.post(
        ApiEndpoints.leads,
        data: {
          'installerId': widget.installer.id,
          'notes': _notesCtrl.text.trim().isEmpty
              ? null
              : _notesCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      Navigator.pop(context);
      widget.onBooked(widget.strings.bookSuccess);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final installer = widget.installer;
    final s = widget.strings;

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Installer summary
            Row(
              children: [
                _Avatar(installer: installer, featured: installer.isFeatured),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(installer.companyName,
                          style: const TextStyle(
                              color: _C.textPrim,
                              fontSize: 17,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Text('${installer.city} · ${installer.district}',
                          style: const TextStyle(
                              color: _C.textSec, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Text(s.bookSub,
                style: const TextStyle(color: _C.textSec, fontSize: 14),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),

            // Notes field
            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: const TextStyle(color: _C.textPrim),
              decoration: InputDecoration(
                hintText: s.notesHint,
                hintStyle: const TextStyle(color: _C.textSec),
                filled: true,
                fillColor: _C.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: _C.saffron, width: 1.5),
                ),
              ),
            ),

            // Error
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!,
                  style: const TextStyle(
                      color: _C.error, fontSize: 13)),
            ],
            const SizedBox(height: 20),

            // Confirm button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _C.saffron,
                  foregroundColor: Colors.black,
                  disabledBackgroundColor:
                      _C.saffron.withOpacity(0.4),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.black54))
                    : Text(s.confirmBook,
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
