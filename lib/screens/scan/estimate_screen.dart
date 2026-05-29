import 'dart:io';
import 'package:flutter/material.dart';

// ── Colour tokens ─────────────────────────────────────────────────────────────

class _C {
  static const bg       = Color(0xFF0B1F3A);
  static const card     = Color(0xFF13294B);
  static const saffron  = Color(0xFFFF9933);
  static const green    = Color(0xFF138808);
  static const blue     = Color(0xFF1E88E5);
  static const textPrim = Colors.white;
  static const textSec  = Color(0xFFB0BEC5);
  static const divider  = Color(0x14FFFFFF);
}

// ── Tier metadata ─────────────────────────────────────────────────────────────

class _TierMeta {
  final String key;
  final Color  color;
  final IconData icon;
  final bool   recommended;

  const _TierMeta(this.key, this.color, this.icon,
      {this.recommended = false});

  static const all = [
    _TierMeta('saver',  _C.green,   Icons.eco_rounded),
    _TierMeta('smart',  _C.saffron, Icons.star_rounded, recommended: true),
    _TierMeta('shield', _C.blue,    Icons.shield_rounded),
  ];
}

// ── Helpers ───────────────────────────────────────────────────────────────────

/// Formats [amount] as Indian rupees: ₹1,45,000
String _rupees(num amount) {
  final n = amount.round().abs();
  final sign = amount < 0 ? '-' : '';

  if (n < 1000) return '$sign₹$n';

  final s     = n.toString();
  final last3 = s.substring(s.length - 3);
  var   rest  = s.substring(0, s.length - 3);

  final buf = StringBuffer();
  while (rest.length > 2) {
    buf.write(',${rest.substring(rest.length - 2)}');
    rest = rest.substring(0, rest.length - 2);
  }
  buf.write(',$last3');

  return '$sign₹$rest${buf.toString()}';
}

/// Converts months to "4 yrs 2 mo" or "11 mo"
String _payback(int months) {
  if (months <= 0) return '—';
  if (months < 12) return '$months mo';
  final y = months ~/ 12;
  final m = months % 12;
  return m == 0 ? '$y yrs' : '$y yrs $m mo';
}

// ── Screen ────────────────────────────────────────────────────────────────────

class EstimateScreen extends StatelessWidget {
  const EstimateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final estimate        = args['estimate']        as Map<String, dynamic>;
    final aiImageUrl      = args['aiImageUrl']      as String?;
    final localPhotoPath  = args['localPhotoPath']  as String?;

    // Top-level fields
    final panelCount   = estimate['panelCount']        as int;
    final systemKw     = (estimate['systemSizeKw']     as num).toDouble();
    final subsidy      = (estimate['subsidyAmount']    as num);
    final monthlySave  = (estimate['monthlySavings']   as num);
    final evSavings    = estimate['evMonthlySavings']  as num?;

    return Scaffold(
      backgroundColor: _C.bg,
      body: CustomScrollView(
        slivers: [
          // ── Hero image app bar ─────────────────────────────────────────────
          SliverAppBar(
            backgroundColor: _C.bg,
            expandedHeight: 260,
            pinned: true,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text('Solar Estimate',
                style: TextStyle(
                    color: _C.textPrim, fontWeight: FontWeight.bold)),
            flexibleSpace: FlexibleSpaceBar(
              background: _HeroImage(url: aiImageUrl, localPath: localPhotoPath),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Summary strip ─────────────────────────────────────────
                _SummaryStrip(
                  panelCount: panelCount,
                  systemKw: systemKw,
                  monthlySave: monthlySave,
                ),
                const SizedBox(height: 16),

                // ── Subsidy banner ─────────────────────────────────────────
                _SubsidyBanner(subsidy: subsidy),
                const SizedBox(height: 24),

                // ── EV savings (if applicable) ─────────────────────────────
                if (evSavings != null && evSavings > 0) ...[
                  _EvSavingsCard(evSavings: evSavings),
                  const SizedBox(height: 24),
                ],

                // ── Tier section header ────────────────────────────────────
                const _SectionHeader('Choose your solar package'),
                const SizedBox(height: 14),

                // ── 3 tier cards ───────────────────────────────────────────
                for (final meta in _TierMeta.all) ...[
                  _TierCard(
                    context: context,
                    tier: estimate[meta.key] as Map<String, dynamic>,
                    meta: meta,
                    systemKw: systemKw,
                    panelCount: panelCount,
                    subsidyAmount: subsidy,
                  ),
                  const SizedBox(height: 14),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero image ─────────────────────────────────────────────────────────────────

class _HeroImage extends StatelessWidget {
  final String? url;
  final String? localPath;
  const _HeroImage({this.url, this.localPath});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // AI image → local uploaded photo → gradient placeholder
        if (url != null)
          Image.network(url!, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _localOrPlaceholder())
        else
          _localOrPlaceholder(),

        // Bottom gradient so text/stats are readable
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.45, 1.0],
              colors: [Colors.transparent, _C.bg],
            ),
          ),
        ),

        // Bottom-left label
        Positioned(
          left: 18,
          bottom: 16,
          child: Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  color: _C.saffron, size: 15),
              const SizedBox(width: 6),
              Text(
                url != null
                    ? 'AI-generated visualisation'
                    : localPath != null
                        ? 'Your uploaded rooftop'
                        : 'Rooftop solar estimate',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.7), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _localOrPlaceholder() {
    if (localPath != null) {
      return Image.file(File(localPath!), fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _gradient());
    }
    return _gradient();
  }

  Widget _gradient() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A3A6B), Color(0xFF0B1F3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.wb_sunny_rounded, color: _C.saffron, size: 72),
      ),
    );
  }
}

// ── Summary strip ─────────────────────────────────────────────────────────────

class _SummaryStrip extends StatelessWidget {
  final int panelCount;
  final double systemKw;
  final num monthlySave;

  const _SummaryStrip({
    required this.panelCount,
    required this.systemKw,
    required this.monthlySave,
  });

  @override
  Widget build(BuildContext context) {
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
              icon: Icons.solar_power_rounded,
              color: _C.saffron,
              value: '${systemKw.toStringAsFixed(1)} kW',
              label: 'System size'),
          _VertDivider(),
          _StatCell(
              icon: Icons.grid_view_rounded,
              color: _C.green,
              value: '$panelCount',
              label: 'Panels'),
          _VertDivider(),
          _StatCell(
              icon: Icons.savings_rounded,
              color: _C.blue,
              value: _rupees(monthlySave),
              label: 'Monthly saving'),
        ],
      ),
    );
  }
}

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
                  fontSize: 14)),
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

// ── Subsidy banner ────────────────────────────────────────────────────────────

class _SubsidyBanner extends StatelessWidget {
  final num subsidy;
  const _SubsidyBanner({required this.subsidy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _C.green.withOpacity(0.18),
            _C.green.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _C.green.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_rounded,
                color: _C.green, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PM Surya Ghar subsidy: ${_rupees(subsidy)}',
                    style: const TextStyle(
                        color: _C.textPrim,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 2),
                const Text('Muft Bijli Yojana — deducted from all packages',
                    style: TextStyle(color: _C.textSec, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── EV savings card ───────────────────────────────────────────────────────────

class _EvSavingsCard extends StatelessWidget {
  final num evSavings;
  const _EvSavingsCard({required this.evSavings});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _C.blue.withOpacity(0.18),
            _C.blue.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.blue.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _C.blue.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.electric_bolt_rounded,
                color: _C.blue, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EV charging savings: ${_rupees(evSavings)}/mo',
                    style: const TextStyle(
                        color: _C.textPrim,
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 2),
                const Text('Estimated monthly fuel cost saved by charging at home',
                    style: TextStyle(color: _C.textSec, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(
            color: _C.textPrim,
            fontSize: 18,
            fontWeight: FontWeight.bold));
  }
}

// ── Tier card ─────────────────────────────────────────────────────────────────

class _TierCard extends StatelessWidget {
  final BuildContext context;
  final Map<String, dynamic> tier;
  final _TierMeta meta;
  final double systemKw;
  final int panelCount;
  final num subsidyAmount;

  const _TierCard({
    required this.context,
    required this.tier,
    required this.meta,
    required this.systemKw,
    required this.panelCount,
    required this.subsidyAmount,
  });

  @override
  Widget build(BuildContext _) {
    final tierName    = tier['tierName']           as String;
    final totalCost   = tier['totalCost']          as num;
    final netCost     = tier['netCostAfterSubsidy'] as num;
    final monthlySave = tier['monthlySavings']     as num;
    final paybackMo   = tier['paybackMonths']      as int;
    final brand       = tier['panelBrand']         as String;
    final warranty    = tier['warranty']           as String;
    final roi25yr     = (monthlySave * 300) - netCost;

    return Container(
      decoration: BoxDecoration(
        color: meta.recommended
            ? _C.saffron.withOpacity(0.06)
            : _C.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: meta.recommended
              ? _C.saffron.withOpacity(0.6)
              : _C.divider,
          width: meta.recommended ? 1.5 : 1,
        ),
        boxShadow: meta.recommended
            ? [
                BoxShadow(
                  color: _C.saffron.withOpacity(0.12),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          // ── Card header ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: meta.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(meta.icon, color: meta.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tierName,
                          style: const TextStyle(
                              color: _C.textPrim,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Text(brand,
                          style: const TextStyle(
                              color: _C.textSec, fontSize: 13)),
                    ],
                  ),
                ),
                if (meta.recommended)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _C.saffron,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded,
                            color: Colors.black, size: 13),
                        SizedBox(width: 3),
                        Text('Recommended',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ── Warranty pill ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: meta.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: meta.color.withOpacity(0.3)),
                ),
                child: Text(warranty,
                    style: TextStyle(
                        color: meta.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),

          const SizedBox(height: 16),
          Divider(color: _C.divider, height: 1),

          // ── Financials grid ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              children: [
                _FinRow(
                  label: 'System size',
                  value:
                      '${systemKw.toStringAsFixed(1)} kW · $panelCount panels',
                  valueColor: _C.textPrim,
                ),
                const SizedBox(height: 10),
                _FinRow(
                  label: 'Total cost',
                  value: _rupees(totalCost),
                  valueColor: _C.textPrim,
                ),
                const SizedBox(height: 10),
                _FinRow(
                  label: 'Govt subsidy',
                  value: '− ${_rupees(subsidyAmount)}',
                  valueColor: _C.green,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Divider(
                      color: meta.color.withOpacity(0.2), height: 1),
                ),
                _FinRow(
                  label: 'Net cost',
                  value: _rupees(netCost),
                  valueColor: meta.color,
                  bold: true,
                  fontSize: 16,
                ),
                const SizedBox(height: 12),
                _FinRow(
                  label: 'Monthly savings',
                  value: '${_rupees(monthlySave)}/mo',
                  valueColor: _C.textPrim,
                ),
                const SizedBox(height: 10),
                _FinRow(
                  label: 'Payback period',
                  value: _payback(paybackMo),
                  valueColor: _C.textPrim,
                ),
                const SizedBox(height: 10),
                _FinRow(
                  label: '25-year ROI',
                  value: roi25yr >= 0
                      ? '${_rupees(roi25yr)} profit'
                      : '${_rupees(roi25yr.abs())} loss',
                  valueColor:
                      roi25yr >= 0 ? _C.green : const Color(0xFFFF5252),
                ),
              ],
            ),
          ),

          // ── Book Now button ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/installers',
                  arguments: {
                    'selectedTier': tierName,
                    'systemKw': systemKw,
                  },
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: meta.color,
                  foregroundColor:
                      meta.recommended ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  'Book Now — $tierName',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Financial row ─────────────────────────────────────────────────────────────

class _FinRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool bold;
  final double fontSize;

  const _FinRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.bold = false,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: _C.textSec, fontSize: 13)),
        Text(value,
            style: TextStyle(
                color: valueColor,
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
  }
}
