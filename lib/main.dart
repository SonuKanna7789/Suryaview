import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'core/api_service.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/scan/roof_scan_screen.dart';
import 'screens/scan/estimate_screen.dart';
import 'screens/installers/installers_screen.dart';
import 'screens/installers/installer_detail_screen.dart';
import 'screens/leads/my_leads_screen.dart';

void main() {
  runApp(const SuryaViewApp());
}

class SuryaViewApp extends StatelessWidget {
  const SuryaViewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SuryaView',
      navigatorKey: ApiService.navigatorKey,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.navy,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const HomeScreen(),
        '/scan': (_) => const RoofScanScreen(),
        '/scan/result': (_) => const EstimateScreen(),
        '/installers': (_) => const InstallersScreen(),
        '/installer-detail': (_) => const InstallerDetailScreen(),
        '/leads': (_) => const MyLeadsScreen(),
      },
    );
  }
}

class AppColors {
  static const navy = Color(0xFF0B1F3A);
  static const card = Color(0xFF13294B);
  static const yellow = Color(0xFFFFC107);
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Text(
                'SuryaView ☀️',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Estimate rooftop solar savings, analyze your roof, and compare verified installers.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Get Solar Estimate',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EstimateInputScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class EstimateInputScreen extends StatefulWidget {
  const EstimateInputScreen({super.key});

  @override
  State<EstimateInputScreen> createState() => _EstimateInputScreenState();
}

class _EstimateInputScreenState extends State<EstimateInputScreen> {
  File? rooftopImage;
  File? billImage;

  final ImagePicker picker = ImagePicker();

  Future<void> pickRooftopImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => rooftopImage = File(image.path));
    }
  }

  Future<void> pickBillImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => billImage = File(image.path));
    }
  }

  Widget buildInputField({
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }

  Widget buildUploadCard({
    required String title,
    required VoidCallback onTap,
    File? imageFile,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            const Icon(Icons.upload_rounded, color: Colors.white, size: 34),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            if (imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  imageFile,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              const Text(
                'Tap to capture image',
                style: TextStyle(color: Colors.white54),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Solar Estimate', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tell us about your home',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'We’ll use this information to estimate your rooftop solar savings.',
              style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 32),
            buildInputField(
              hint: 'Monthly electricity bill (₹)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            buildInputField(hint: 'City (e.g. Hyderabad)'),
            const SizedBox(height: 28),
            buildUploadCard(
              title: 'Upload Rooftop Photo',
              onTap: pickRooftopImage,
              imageFile: rooftopImage,
            ),
            const SizedBox(height: 20),
            buildUploadCard(
              title: 'Upload Electricity Bill',
              onTap: pickBillImage,
              imageFile: billImage,
            ),
            const SizedBox(height: 36),
            PrimaryButton(
              text: 'Generate Estimate',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AnalysisLoadingScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class AnalysisLoadingScreen extends StatefulWidget {
  const AnalysisLoadingScreen({super.key});

  @override
  State<AnalysisLoadingScreen> createState() => _AnalysisLoadingScreenState();
}

class _AnalysisLoadingScreenState extends State<AnalysisLoadingScreen> {
  int currentStep = 0;

  final List<String> steps = [
    'Analyzing rooftop geometry...',
    'Checking sunlight exposure...',
    'Estimating subsidy eligibility...',
    'Matching verified installers...',
  ];

  @override
  void initState() {
    super.initState();

    Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (currentStep < steps.length - 1) {
        setState(() => currentStep++);
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 700), () {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const EstimateResultScreen(),
            ),
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(Icons.auto_awesome, color: AppColors.yellow, size: 54),
              const SizedBox(height: 24),
              const Text(
                'Analyzing your solar potential',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'SuryaView is reviewing your bill, rooftop photo, and local solar conditions.',
                style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 44),
              LinearProgressIndicator(
                value: (currentStep + 1) / steps.length,
                minHeight: 8,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.yellow),
                borderRadius: BorderRadius.circular(20),
              ),
              const SizedBox(height: 28),
              Text(
                steps[currentStep],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class EstimateResultScreen extends StatelessWidget {
  const EstimateResultScreen({super.key});

  Widget tag(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 10, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.yellow.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.yellow.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.yellow,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget resultCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: AppColors.yellow.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.yellow, size: 28),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget aiAnalysisCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.yellow),
              SizedBox(width: 10),
              Text(
                'AI Roof Analysis',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 22),

          const Text('AI Confidence', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: 0.94,
              minHeight: 9,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.yellow),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '94% confidence based on rooftop visibility and city solar index',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),

          const SizedBox(height: 24),
          const Text('Roof Suitability', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          const Text(
            'Excellent (92%)',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text('Sunlight Exposure', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          const Text(
            'High',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          const Text('Recommended Placement', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          const Text(
            'South-West facing rooftop',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),

          Wrap(
            children: [
              tag('Best ROI'),
              tag('High Sunlight'),
              tag('3kW Recommended'),
              tag('Subsidy Eligible'),
            ],
          ),

          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Your rooftop appears highly suitable for solar installation with strong yearly savings potential and excellent sunlight exposure.',
              style: TextStyle(color: Colors.white70, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Your Solar Estimate', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Here’s your estimated solar plan',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Based on your monthly bill, city, and rooftop photo.',
              style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 32),

            resultCard(
              icon: Icons.savings_rounded,
              title: 'Estimated Monthly Savings',
              value: '₹2,450',
              subtitle: 'Approximate bill reduction per month',
            ),
            resultCard(
              icon: Icons.solar_power_rounded,
              title: 'Recommended System Size',
              value: '3 kW',
              subtitle: 'Suitable for medium household usage',
            ),
            resultCard(
              icon: Icons.currency_rupee_rounded,
              title: 'Estimated Subsidy',
              value: '₹78,000',
              subtitle: 'Based on PM Surya Ghar central subsidy',
            ),
            resultCard(
              icon: Icons.schedule_rounded,
              title: 'Payback Period',
              value: '4.2 years',
              subtitle: 'Estimated time to recover investment',
            ),

            const SizedBox(height: 10),
            aiAnalysisCard(),
            const SizedBox(height: 24),

            PrimaryButton(
              text: 'Compare Installers',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const InstallerComparisonScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class InstallerComparisonScreen extends StatelessWidget {
  const InstallerComparisonScreen({super.key});

  void showInstallerDetails(
    BuildContext context, {
    required String name,
    required String price,
    required String rating,
    required String warranty,
    required String timeline,
    required String badge,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Wrap(
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.yellow,
                    child: Icon(Icons.solar_power_rounded, color: Colors.black),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                badge,
                style: const TextStyle(
                  color: AppColors.yellow,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Estimated Price: $price\nRating: $rating\nWarranty: $warranty\nInstallation Timeline: $timeline',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'This installer is matched based on price transparency, local availability, warranty coverage, and response time.',
                style: TextStyle(color: Colors.white60, height: 1.6),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                text: 'Request Quote',
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget smallInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget installerCard(
    BuildContext context, {
    required String name,
    required String price,
    required String rating,
    required String warranty,
    required String timeline,
    required String badge,
  }) {
    return GestureDetector(
      onTap: () {
        showInstallerDetails(
          context,
          name: name,
          price: price,
          rating: rating,
          warranty: warranty,
          timeline: timeline,
          badge: badge,
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.yellow,
                  child: Icon(Icons.solar_power_rounded, color: Colors.black),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        badge,
                        style: const TextStyle(
                          color: AppColors.yellow,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  rating,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(color: Colors.white.withValues(alpha: 0.08)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                smallInfo('Estimated Price', price),
                smallInfo('Warranty', warranty),
                smallInfo('Timeline', timeline),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () {
                  showInstallerDetails(
                    context,
                    name: name,
                    price: price,
                    rating: rating,
                    warranty: warranty,
                    timeline: timeline,
                    badge: badge,
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.yellow),
                  foregroundColor: AppColors.yellow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Compare Installers', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verified solar installers near you',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Compare price, warranty, ratings, and installation timelines before booking.',
              style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 30),

            installerCard(
              context,
              name: 'Tata Power Solar',
              price: '₹1.45L',
              rating: '⭐ 4.8',
              warranty: '25 yrs',
              timeline: '12 days',
              badge: 'Premium verified partner',
            ),
            installerCard(
              context,
              name: 'Adani Solar Partner',
              price: '₹1.38L',
              rating: '⭐ 4.6',
              warranty: '25 yrs',
              timeline: '15 days',
              badge: 'Best value option',
            ),
            installerCard(
              context,
              name: 'Local Telangana Installer',
              price: '₹1.32L',
              rating: '⭐ 4.4',
              warranty: '20 yrs',
              timeline: '9 days',
              badge: 'Fastest installation',
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}