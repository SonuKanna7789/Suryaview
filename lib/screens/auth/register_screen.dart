import 'package:flutter/material.dart';
import '../../core/auth_service.dart';

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String title;
  final String subtitle;
  final String name;
  final String nameHint;
  final String phone;
  final String phoneHint;
  final String email;
  final String emailHint;
  final String password;
  final String passwordHint;
  final String langLabel;
  final String registerBtn;
  final String hasAccount;
  final String loginLink;
  final String nameRequired;
  final String nameMin;
  final String phoneRequired;
  final String phoneInvalid;
  final String passwordRequired;
  final String passwordMin;
  final String emailInvalid;

  const _S({
    required this.title,
    required this.subtitle,
    required this.name,
    required this.nameHint,
    required this.phone,
    required this.phoneHint,
    required this.email,
    required this.emailHint,
    required this.password,
    required this.passwordHint,
    required this.langLabel,
    required this.registerBtn,
    required this.hasAccount,
    required this.loginLink,
    required this.nameRequired,
    required this.nameMin,
    required this.phoneRequired,
    required this.phoneInvalid,
    required this.passwordRequired,
    required this.passwordMin,
    required this.emailInvalid,
  });

  static const en = _S(
    title: 'Create account',
    subtitle: 'Join SuryaView and start saving with solar',
    name: 'Full name',
    nameHint: 'Your name',
    phone: 'Phone number',
    phoneHint: '10-digit mobile number',
    email: 'Email (optional)',
    emailHint: 'your@email.com',
    password: 'Password',
    passwordHint: 'Minimum 6 characters',
    langLabel: 'Preferred language',
    registerBtn: 'Create account',
    hasAccount: 'Already have an account?',
    loginLink: 'Login',
    nameRequired: 'Name is required',
    nameMin: 'Name must be at least 2 characters',
    phoneRequired: 'Phone number is required',
    phoneInvalid: 'Enter a valid 10-digit number',
    passwordRequired: 'Password is required',
    passwordMin: 'Password must be at least 6 characters',
    emailInvalid: 'Enter a valid email address',
  );

  static const te = _S(
    title: 'ఖాతా తెరవండి',
    subtitle: 'SuryaView లో చేరి సోలార్‌తో ఆదా చేయండి',
    name: 'పూర్తి పేరు',
    nameHint: 'మీ పేరు',
    phone: 'ఫోన్ నంబర్',
    phoneHint: '10 అంకెల నంబర్',
    email: 'ఈమెయిల్ (ఐచ్ఛికం)',
    emailHint: 'your@email.com',
    password: 'పాస్‌వర్డ్',
    passwordHint: 'కనీసం 6 అక్షరాలు',
    langLabel: 'ఇష్టమైన భాష',
    registerBtn: 'ఖాతా తెరవండి',
    hasAccount: 'ఇప్పటికే ఖాతా ఉందా?',
    loginLink: 'లాగిన్',
    nameRequired: 'పేరు అవసరం',
    nameMin: 'పేరు కనీసం 2 అక్షరాలు ఉండాలి',
    phoneRequired: 'ఫోన్ నంబర్ అవసరం',
    phoneInvalid: 'సరైన 10 అంకెల నంబర్ నమోదు చేయండి',
    passwordRequired: 'పాస్‌వర్డ్ అవసరం',
    passwordMin: 'పాస్‌వర్డ్ కనీసం 6 అక్షరాలు ఉండాలి',
    emailInvalid: 'సరైన ఈమెయిల్ చిరునామా నమోదు చేయండి',
  );
}

// ── Colours ───────────────────────────────────────────────────────────────────

class _C {
  static const bg       = Color(0xFF0B1F3A);
  static const card     = Color(0xFF13294B);
  static const saffron  = Color(0xFFFF9933);
  static const green    = Color(0xFF138808);
  static const error    = Color(0xFFFF5252);
  static const textPrim = Colors.white;
  static const textSec  = Color(0xFFB0BEC5);
}

// ── Language option ───────────────────────────────────────────────────────────

class _Lang {
  final String code;   // sent to API
  final String label;  // display
  final String flag;

  const _Lang(this.code, this.label, this.flag);

  static const te = _Lang('te', 'తెలుగు', '🇮🇳');
  static const en = _Lang('en', 'English', '🇬🇧');

  static const all = [te, en];
}

// ── Screen ────────────────────────────────────────────────────────────────────

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameFocus  = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passFocus  = FocusNode();
  final _nameCtrl   = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();

  bool _obscure  = true;
  bool _loading  = false;
  _Lang _lang    = _Lang.te;  // default Telugu, also sent to API
  String? _error;

  // UI language tracks the selected lang
  _S get s => _lang.code == 'te' ? _S.te : _S.en;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      await authService.register(RegisterRequest(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        password: _passCtrl.text,
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        language: _lang.code,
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

  Widget _header() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
                colors: [Color(0x33FF9933), Color(0x00FF9933)]),
            border:
                Border.all(color: _C.saffron.withOpacity(0.35), width: 1.5),
          ),
          child: const Icon(Icons.wb_sunny_rounded,
              color: _C.saffron, size: 44),
        ),
        const SizedBox(height: 20),
        Text(s.title,
            style: const TextStyle(
                color: _C.textPrim,
                fontSize: 28,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(s.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: _C.textSec, fontSize: 14, height: 1.5)),
      ],
    );
  }

  InputDecoration _fieldDecor(String label, String hint, IconData icon,
      {bool optional = false}) {
    return InputDecoration(
      labelText: optional ? '$label  (${s.email.split(' ').last})' : label,
      hintText: hint,
      labelStyle: const TextStyle(color: _C.textSec),
      hintStyle: TextStyle(color: _C.textSec.withOpacity(0.5)),
      prefixIcon: Icon(icon, color: _C.saffron, size: 20),
      filled: true,
      fillColor: _C.card,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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

  Widget _nameField() {
    return TextFormField(
      controller: _nameCtrl,
      focusNode: _nameFocus,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _phoneFocus.requestFocus(),
      style: const TextStyle(color: _C.textPrim, fontSize: 16),
      decoration: _fieldDecor(s.name, s.nameHint, Icons.person_outline_rounded),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return s.nameRequired;
        if (v.trim().length < 2) return s.nameMin;
        return null;
      },
    );
  }

  Widget _phoneField() {
    return TextFormField(
      controller: _phoneCtrl,
      focusNode: _phoneFocus,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _emailFocus.requestFocus(),
      style: const TextStyle(color: _C.textPrim, fontSize: 16),
      decoration:
          _fieldDecor(s.phone, s.phoneHint, Icons.phone_android_rounded)
              .copyWith(counterText: ''),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return s.phoneRequired;
        if (!RegExp(r'^\d{10}$').hasMatch(v.trim())) return s.phoneInvalid;
        return null;
      },
    );
  }

  Widget _emailField() {
    return TextFormField(
      controller: _emailCtrl,
      focusNode: _emailFocus,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _passFocus.requestFocus(),
      style: const TextStyle(color: _C.textPrim, fontSize: 16),
      decoration: _fieldDecor(s.email, s.emailHint, Icons.mail_outline_rounded),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return null; // optional
        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v.trim())) {
          return s.emailInvalid;
        }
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
            _obscure
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            color: _C.textSec,
            size: 20,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        ),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return s.passwordRequired;
        if (v.length < 6) return s.passwordMin;
        return null;
      },
    );
  }

  Widget _languageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.langLabel,
            style: const TextStyle(color: _C.textSec, fontSize: 13)),
        const SizedBox(height: 10),
        Row(
          children: _Lang.all.map((lang) {
            final selected = _lang.code == lang.code;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _lang = lang),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: EdgeInsets.only(
                      right: lang == _Lang.all.last ? 0 : 10),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: selected
                        ? _C.saffron.withOpacity(0.15)
                        : _C.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? _C.saffron
                          : Colors.white.withOpacity(0.08),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(lang.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Text(
                        lang.label,
                        style: TextStyle(
                          color: selected ? _C.saffron : _C.textSec,
                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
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
            child: Text(_error!,
                style: const TextStyle(color: _C.error, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _registerButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _loading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _C.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _C.green.withOpacity(0.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white54),
              )
            : Text(
                s.registerBtn,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3),
              ),
      ),
    );
  }

  Widget _loginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(s.hasAccount,
            style: const TextStyle(color: _C.textSec, fontSize: 14)),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          child: Text(
            s.loginLink,
            style: const TextStyle(
                color: _C.saffron,
                fontSize: 14,
                fontWeight: FontWeight.bold),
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
              style: TextStyle(
                  color: _C.textSec.withOpacity(0.6), fontSize: 14)),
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
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Center(child: _header()),
                const SizedBox(height: 36),
                _divider(),
                const SizedBox(height: 28),
                _nameField(),
                const SizedBox(height: 18),
                _phoneField(),
                const SizedBox(height: 18),
                _emailField(),
                const SizedBox(height: 18),
                _passwordField(),
                const SizedBox(height: 24),
                _languageSelector(),
                const SizedBox(height: 24),
                _errorBanner(),
                if (_error != null) const SizedBox(height: 16),
                _registerButton(),
                const SizedBox(height: 28),
                _loginLink(),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
