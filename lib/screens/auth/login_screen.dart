import 'package:flutter/material.dart';
import '../../core/auth_service.dart';

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String welcome;
  final String subtitle;
  final String phone;
  final String phoneHint;
  final String password;
  final String passwordHint;
  final String loginBtn;
  final String noAccount;
  final String registerLink;
  final String phoneRequired;
  final String phoneInvalid;
  final String passwordRequired;

  const _S({
    required this.welcome,
    required this.subtitle,
    required this.phone,
    required this.phoneHint,
    required this.password,
    required this.passwordHint,
    required this.loginBtn,
    required this.noAccount,
    required this.registerLink,
    required this.phoneRequired,
    required this.phoneInvalid,
    required this.passwordRequired,
  });

  static const en = _S(
    welcome: 'Welcome back',
    subtitle: 'Login to manage your solar journey',
    phone: 'Phone number',
    phoneHint: '10-digit mobile number',
    password: 'Password',
    passwordHint: 'Enter your password',
    loginBtn: 'Login',
    noAccount: "Don't have an account?",
    registerLink: 'Register',
    phoneRequired: 'Phone number is required',
    phoneInvalid: 'Enter a valid 10-digit number',
    passwordRequired: 'Password is required',
  );

  static const te = _S(
    welcome: 'తిరిగి స్వాగతం',
    subtitle: 'మీ సోలార్ ప్రయాణాన్ని నిర్వహించండి',
    phone: 'ఫోన్ నంబర్',
    phoneHint: '10 అంకెల నంబర్',
    password: 'పాస్‌వర్డ్',
    passwordHint: 'మీ పాస్‌వర్డ్ నమోదు చేయండి',
    loginBtn: 'లాగిన్',
    noAccount: 'ఖాతా లేదా?',
    registerLink: 'నమోదు చేయండి',
    phoneRequired: 'ఫోన్ నంబర్ అవసరం',
    phoneInvalid: 'సరైన 10 అంకెల నంబర్ నమోదు చేయండి',
    passwordRequired: 'పాస్‌వర్డ్ అవసరం',
  );
}

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg        = Color(0xFF0B1F3A);
  static const card      = Color(0xFF13294B);
  static const saffron   = Color(0xFFFF9933);
  static const green     = Color(0xFF138808);
  static const error     = Color(0xFFFF5252);
  static const textPrim  = Colors.white;
  static const textSec   = Color(0xFFB0BEC5);
}

// ── Screen ────────────────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _phoneFocus  = FocusNode();
  final _passFocus   = FocusNode();
  final _phoneCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();

  bool _obscure   = true;
  bool _loading   = false;
  bool _telugu    = false;
  String? _error;

  _S get s => _telugu ? _S.te : _S.en;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _phoneFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      await authService.login(LoginRequest(
        phone: _phoneCtrl.text.trim(),
        password: _passCtrl.text,
      ));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _langToggle() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => setState(() => _telugu = !_telugu),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _C.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _C.saffron.withOpacity(0.4)),
          ),
          child: Text(
            _telugu ? 'EN' : 'తె',
            style: const TextStyle(
              color: _C.saffron,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _logo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [
              Color(0x33FF9933),
              Color(0x00FF9933),
            ]),
            border: Border.all(color: _C.saffron.withOpacity(0.35), width: 1.5),
          ),
          child: const Icon(Icons.wb_sunny_rounded, color: _C.saffron, size: 44),
        ),
        const SizedBox(height: 20),
        Text(
          s.welcome,
          style: const TextStyle(
            color: _C.textPrim,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          s.subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _C.textSec, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }

  InputDecoration _fieldDecor(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: _C.textSec),
      hintStyle: TextStyle(color: _C.textSec.withOpacity(0.5)),
      prefixIcon: Icon(icon, color: _C.saffron, size: 20),
      filled: true,
      fillColor: _C.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _C.saffron, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _C.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _C.error, width: 1.5),
      ),
      errorStyle: const TextStyle(color: _C.error),
    );
  }

  Widget _phoneField() {
    return TextFormField(
      controller: _phoneCtrl,
      focusNode: _phoneFocus,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _passFocus.requestFocus(),
      style: const TextStyle(color: _C.textPrim, fontSize: 16),
      decoration: _fieldDecor(s.phone, s.phoneHint, Icons.phone_android_rounded)
          .copyWith(counterText: ''),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return s.phoneRequired;
        if (!RegExp(r'^\d{10}$').hasMatch(v.trim())) return s.phoneInvalid;
        return null;
      },
    );
  }

  Widget _passwordField() {
    return TextFormField(
      controller: _passCtrl,
      focusNode: _passFocus,
      obscureText: _obscure,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submit(),
      style: const TextStyle(color: _C.textPrim, fontSize: 16),
      decoration: _fieldDecor(s.password, s.passwordHint, Icons.lock_outline_rounded)
          .copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: _C.textSec,
            size: 20,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return s.passwordRequired;
        return null;
      },
    );
  }

  Widget _errorBanner() {
    if (_error == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _C.error.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.error.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: _C.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(color: _C.error, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loginButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _C.saffron,
          foregroundColor: Colors.black,
          disabledBackgroundColor: _C.saffron.withOpacity(0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.black54,
                ),
              )
            : Text(
                s.loginBtn,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    );
  }

  Widget _registerLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(s.noAccount,
            style: const TextStyle(color: _C.textSec, fontSize: 14)),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/register'),
          child: Text(
            s.registerLink,
            style: const TextStyle(
              color: _C.green,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: Colors.white12, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('☀️',
              style: TextStyle(color: _C.textSec.withOpacity(0.6), fontSize: 14)),
        ),
        const Expanded(child: Divider(color: Colors.white12, thickness: 1)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _langToggle(),
                const SizedBox(height: 32),
                Center(child: _logo()),
                const SizedBox(height: 40),
                _divider(),
                const SizedBox(height: 32),
                _phoneField(),
                const SizedBox(height: 18),
                _passwordField(),
                const SizedBox(height: 20),
                _errorBanner(),
                if (_error != null) const SizedBox(height: 16),
                _loginButton(),
                const SizedBox(height: 28),
                _registerLink(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
