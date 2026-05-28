import 'package:flutter/material.dart';
import '../../core/auth_service.dart';
import '../scan/roof_scan_screen.dart';
import '../installers/installers_screen.dart';

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String greeting;
  final String greetingSub;
  final String myScans;
  final String myScansDesc;
  final String myLeads;
  final String myLeadsDesc;
  final String findInstallers;
  final String findInstallersDesc;
  final String newScan;
  final String newScanSub;
  final String homeTab;
  final String scanTab;
  final String installersTab;
  final String profileTab;
  final String logout;
  final String logoutConfirm;
  final String cancel;
  final String profileTitle;
  final String scanTitle;
  final String installersTitle;

  const _S({
    required this.greeting,
    required this.greetingSub,
    required this.myScans,
    required this.myScansDesc,
    required this.myLeads,
    required this.myLeadsDesc,
    required this.findInstallers,
    required this.findInstallersDesc,
    required this.newScan,
    required this.newScanSub,
    required this.homeTab,
    required this.scanTab,
    required this.installersTab,
    required this.profileTab,
    required this.logout,
    required this.logoutConfirm,
    required this.cancel,
    required this.profileTitle,
    required this.scanTitle,
    required this.installersTitle,
  });

  static const en = _S(
    greeting: 'Welcome back',
    greetingSub: 'Your solar journey continues ☀️',
    myScans: 'My Scans',
    myScansDesc: 'View your rooftop analyses',
    myLeads: 'My Leads',
    myLeadsDesc: 'Track your installer bookings',
    findInstallers: 'Find Installers',
    findInstallersDesc: 'Compare verified solar partners',
    newScan: 'Start a new roof scan',
    newScanSub: 'Upload photo → get instant estimate',
    homeTab: 'Home',
    scanTab: 'Scan',
    installersTab: 'Installers',
    profileTab: 'Profile',
    logout: 'Logout',
    logoutConfirm: 'Are you sure you want to logout?',
    cancel: 'Cancel',
    profileTitle: 'My Profile',
    scanTitle: 'Roof Scan',
    installersTitle: 'Installers',
  );

  static const te = _S(
    greeting: 'తిరిగి స్వాగతం',
    greetingSub: 'మీ సోలార్ ప్రయాణం కొనసాగుతుంది ☀️',
    myScans: 'నా స్కాన్‌లు',
    myScansDesc: 'మీ పైకప్పు విశ్లేషణలు చూడండి',
    myLeads: 'నా లీడ్‌లు',
    myLeadsDesc: 'ఇన్‌స్టాలర్ బుకింగ్‌లు ట్రాక్ చేయండి',
    findInstallers: 'ఇన్‌స్టాలర్లను కనుగొనండి',
    findInstallersDesc: 'ధృవీకరించిన సోలార్ భాగస్వాముల పోల్చండి',
    newScan: 'కొత్త స్కాన్ ప్రారంభించండి',
    newScanSub: 'ఫోటో అప్‌లోడ్ చేయండి → అంచనా పొందండి',
    homeTab: 'హోమ్',
    scanTab: 'స్కాన్',
    installersTab: 'ఇన్‌స్టాలర్లు',
    profileTab: 'ప్రొఫైల్',
    logout: 'లాగ్ అవుట్',
    logoutConfirm: 'మీరు నిజంగా లాగ్ అవుట్ చేయాలనుకుంటున్నారా?',
    cancel: 'రద్దు',
    profileTitle: 'నా ప్రొఫైల్',
    scanTitle: 'రూఫ్ స్కాన్',
    installersTitle: 'ఇన్‌స్టాలర్లు',
  );
}

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg       = Color(0xFF0B1F3A);
  static const card     = Color(0xFF13294B);
  static const saffron  = Color(0xFFFF9933);
  static const green    = Color(0xFF138808);
  static const blue     = Color(0xFF1E88E5);
  static const textPrim = Colors.white;
  static const textSec  = Color(0xFFB0BEC5);
  static const navBg    = Color(0xFF0F2545);
}

// ── Home screen ───────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex  = 0;
  AuthUser? _user;
  bool _loading  = true;

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    try {
      final user = await authService.me();
      if (mounted) setState(() { _user = user; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  _S get s => (_user?.language == 'te') ? _S.te : _S.en;

  void _onTabTap(int index) => setState(() => _tabIndex = index);

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _C.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout', style: TextStyle(color: _C.textPrim)),
        content: Text(s.logoutConfirm,
            style: const TextStyle(color: _C.textSec)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel,
                style: const TextStyle(color: _C.textSec)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.logout,
                style: const TextStyle(
                    color: _C.saffron, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await authService.logout();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _DashboardTab(
            user: _user,
            loading: _loading,
            strings: s,
            onRefresh: _fetchUser,
            onTabSwitch: _onTabTap,
          ),
          RoofScanScreen(telugu: _user?.language == 'te'),
          InstallersScreen(telugu: _user?.language == 'te'),
          _ProfileTab(user: _user, strings: s, onLogout: _logout),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _tabIndex,
        onTap: _onTabTap,
        strings: s,
      ),
    );
  }
}

// ── Bottom nav ────────────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final _S strings;

  const _BottomNav({
    required this.currentIndex,
    required this.onTap,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _C.navBg,
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: _C.saffron,
        unselectedItemColor: _C.textSec,
        selectedLabelStyle: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_rounded),
            label: strings.homeTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.document_scanner_outlined),
            activeIcon: const Icon(Icons.document_scanner_rounded),
            label: strings.scanTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.solar_power_outlined),
            activeIcon: const Icon(Icons.solar_power_rounded),
            label: strings.installersTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline_rounded),
            activeIcon: const Icon(Icons.person_rounded),
            label: strings.profileTab,
          ),
        ],
      ),
    );
  }
}

// ── Dashboard tab ─────────────────────────────────────────────────────────────

class _DashboardTab extends StatelessWidget {
  final AuthUser? user;
  final bool loading;
  final _S strings;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onTabSwitch;

  const _DashboardTab({
    required this.user,
    required this.loading,
    required this.strings,
    required this.onRefresh,
    required this.onTabSwitch,
  });

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return '🌅';
    if (hour < 17) return '☀️';
    return '🌙';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: _C.saffron,
      backgroundColor: _C.card,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: _C.bg,
            expandedHeight: 140,
            floating: true,
            snap: true,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: _WelcomeHeader(
                user: user,
                loading: loading,
                emoji: _timeGreeting(),
                strings: strings,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _NewScanBanner(strings: strings, onTap: () => onTabSwitch(1)),
                const SizedBox(height: 24),
                _DashboardCard(
                  icon: Icons.roofing_rounded,
                  color: _C.saffron,
                  title: strings.myScans,
                  description: strings.myScansDesc,
                  onTap: () => onTabSwitch(1),
                ),
                const SizedBox(height: 14),
                _DashboardCard(
                  icon: Icons.handshake_rounded,
                  color: _C.green,
                  title: strings.myLeads,
                  description: strings.myLeadsDesc,
                  onTap: () => Navigator.pushNamed(context, '/leads'),
                ),
                const SizedBox(height: 14),
                _DashboardCard(
                  icon: Icons.solar_power_rounded,
                  color: _C.blue,
                  title: strings.findInstallers,
                  description: strings.findInstallersDesc,
                  onTap: () => onTabSwitch(2),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Welcome header ────────────────────────────────────────────────────────────

class _WelcomeHeader extends StatelessWidget {
  final AuthUser? user;
  final bool loading;
  final String emoji;
  final _S strings;

  const _WelcomeHeader({
    required this.user,
    required this.loading,
    required this.emoji,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 16),
      decoration: BoxDecoration(
        color: _C.bg,
        border: Border(
            bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: loading
                          ? _Shimmer(width: 140, height: 22)
                          : Text(
                              '${strings.greeting}, ${user?.name.split(' ').first ?? ''}',
                              style: const TextStyle(
                                color: _C.textPrim,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(strings.greetingSub,
                    style: const TextStyle(
                        color: _C.textSec, fontSize: 13)),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _C.saffron.withOpacity(0.15),
              border: Border.all(
                  color: _C.saffron.withOpacity(0.35), width: 1.5),
            ),
            child: const Icon(Icons.wb_sunny_rounded,
                color: _C.saffron, size: 24),
          ),
        ],
      ),
    );
  }
}

// ── New scan banner ───────────────────────────────────────────────────────────

class _NewScanBanner extends StatelessWidget {
  final _S strings;
  final VoidCallback onTap;

  const _NewScanBanner({required this.strings, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _C.saffron.withOpacity(0.85),
              const Color(0xFFE65100),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: _C.saffron.withOpacity(0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.add_a_photo_rounded,
                  color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.newScan,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.newScanSub,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}

// ── Dashboard card ────────────────────────────────────────────────────────────

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _C.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: _C.textPrim,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description,
                      style: const TextStyle(
                          color: _C.textSec, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: _C.textSec.withOpacity(0.5), size: 22),
          ],
        ),
      ),
    );
  }
}

// ── Profile tab ───────────────────────────────────────────────────────────────

class _ProfileTab extends StatelessWidget {
  final AuthUser? user;
  final _S strings;
  final VoidCallback onLogout;

  const _ProfileTab({
    required this.user,
    required this.strings,
    required this.onLogout,
  });

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label,
                style: const TextStyle(color: _C.textSec, fontSize: 14)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value ?? '—',
              style: const TextStyle(
                  color: _C.textPrim,
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.profileTitle,
                style: const TextStyle(
                    color: _C.textPrim,
                    fontSize: 26,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 28),
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.saffron.withOpacity(0.15),
                  border: Border.all(
                      color: _C.saffron.withOpacity(0.4), width: 2),
                ),
                child: user?.profilePhotoUrl != null
                    ? ClipOval(
                        child: Image.network(user!.profilePhotoUrl!,
                            fit: BoxFit.cover))
                    : const Icon(Icons.person_rounded,
                        color: _C.saffron, size: 44),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                user?.name ?? '',
                style: const TextStyle(
                    color: _C.textPrim,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
            if (user?.isVerified == true) ...[
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _C.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: _C.green.withOpacity(0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded,
                          color: _C.green, size: 14),
                      SizedBox(width: 4),
                      Text('Verified',
                          style: TextStyle(
                              color: _C.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: _C.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Colors.white.withOpacity(0.06)),
              ),
              child: Column(
                children: [
                  _infoRow('Phone', user?.phone),
                  Divider(
                      color: Colors.white.withOpacity(0.06),
                      height: 1),
                  _infoRow('Email', user?.email),
                  Divider(
                      color: Colors.white.withOpacity(0.06),
                      height: 1),
                  _infoRow('Role', user?.role),
                  Divider(
                      color: Colors.white.withOpacity(0.06),
                      height: 1),
                  _infoRow('Language',
                      user?.language == 'te' ? 'తెలుగు' : 'English'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded,
                    color: _C.saffron, size: 20),
                label: Text(strings.logout,
                    style: const TextStyle(
                        color: _C.saffron,
                        fontSize: 15,
                        fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                      color: _C.saffron.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shimmer placeholder ───────────────────────────────────────────────────────

class _Shimmer extends StatelessWidget {
  final double width;
  final double height;

  const _Shimmer({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
