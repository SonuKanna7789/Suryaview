import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_service.dart';
import '../../core/constants.dart';
import '../../core/openai_service.dart';

// ── Localised strings ─────────────────────────────────────────────────────────

class _S {
  final String title;
  final String photoSection;
  final String takePhoto;
  final String chooseGallery;
  final String changePhoto;
  final String photoRequired;
  final String roofArea;
  final String roofAreaHint;
  final String roofAreaRequired;
  final String roofAreaInvalid;
  final String monthlyBill;
  final String monthlyBillHint;
  final String billRequired;
  final String billInvalid;
  final String evSection;
  final String evToggle;
  final String evType;
  final String evTwo;
  final String evFour;
  final String submitBtn;
  final String stepUpload;
  final String stepEstimate;
  final String stepVisualize;
  final String successMsg;

  const _S({
    required this.title,
    required this.photoSection,
    required this.takePhoto,
    required this.chooseGallery,
    required this.changePhoto,
    required this.photoRequired,
    required this.roofArea,
    required this.roofAreaHint,
    required this.roofAreaRequired,
    required this.roofAreaInvalid,
    required this.monthlyBill,
    required this.monthlyBillHint,
    required this.billRequired,
    required this.billInvalid,
    required this.evSection,
    required this.evToggle,
    required this.evType,
    required this.evTwo,
    required this.evFour,
    required this.submitBtn,
    required this.stepUpload,
    required this.stepEstimate,
    required this.stepVisualize,
    required this.successMsg,
  });

  static const en = _S(
    title: 'Roof Scan',
    photoSection: 'Rooftop photo',
    takePhoto: 'Take photo',
    chooseGallery: 'Choose from gallery',
    changePhoto: 'Change photo',
    photoRequired: 'Please add a rooftop photo',
    roofArea: 'Usable roof area (sq ft)',
    roofAreaHint: 'e.g. 500',
    roofAreaRequired: 'Roof area is required',
    roofAreaInvalid: 'Enter a valid area greater than 0',
    monthlyBill: 'Monthly electricity bill (₹)',
    monthlyBillHint: 'e.g. 3000',
    billRequired: 'Monthly bill is required',
    billInvalid: 'Enter a valid amount greater than 0',
    evSection: 'Electric vehicle',
    evToggle: 'I have an electric vehicle',
    evType: 'Vehicle type',
    evTwo: '🛵  2-Wheeler',
    evFour: '🚗  4-Wheeler',
    submitBtn: 'Get Solar Estimate',
    stepUpload: 'Uploading photo...',
    stepEstimate: 'Calculating your solar estimate...',
    stepVisualize: 'Generating solar visualisation...',
    successMsg: 'Estimate ready!',
  );

  static const te = _S(
    title: 'రూఫ్ స్కాన్',
    photoSection: 'పైకప్పు ఫోటో',
    takePhoto: 'ఫోటో తీయండి',
    chooseGallery: 'గ్యాలరీ నుండి ఎంచుకోండి',
    changePhoto: 'ఫోటో మార్చండి',
    photoRequired: 'పైకప్పు ఫోటో జోడించండి',
    roofArea: 'ఉపయోగించదగిన పైకప్పు వైశాల్యం (చ.అ.)',
    roofAreaHint: 'ఉదా. 500',
    roofAreaRequired: 'పైకప్పు వైశాల్యం అవసరం',
    roofAreaInvalid: 'సరైన విలువ నమోదు చేయండి',
    monthlyBill: 'నెలవారీ విద్యుత్ బిల్లు (₹)',
    monthlyBillHint: 'ఉదా. 3000',
    billRequired: 'నెలవారీ బిల్లు అవసరం',
    billInvalid: 'సరైన మొత్తం నమోదు చేయండి',
    evSection: 'ఎలక్ట్రిక్ వాహనం',
    evToggle: 'నాకు ఎలక్ట్రిక్ వాహనం ఉంది',
    evType: 'వాహన రకం',
    evTwo: '🛵  2-వీలర్',
    evFour: '🚗  4-వీలర్',
    submitBtn: 'సోలార్ అంచనా పొందండి',
    stepUpload: 'ఫోటో అప్‌లోడ్ అవుతోంది...',
    stepEstimate: 'మీ సోలార్ అంచనా లెక్కిస్తోంది...',
    stepVisualize: 'సోలార్ విజువలైజేషన్ తయారవుతోంది...',
    successMsg: 'అంచనా సిద్ధం!',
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

// ── Screen ────────────────────────────────────────────────────────────────────

class RoofScanScreen extends StatefulWidget {
  final bool telugu;

  const RoofScanScreen({super.key, this.telugu = false});

  @override
  State<RoofScanScreen> createState() => _RoofScanScreenState();
}

class _RoofScanScreenState extends State<RoofScanScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _areaCntrl = TextEditingController();
  final _billCtrl  = TextEditingController();
  final _picker    = ImagePicker();

  File?   _photo;
  bool    _hasEV        = false;
  String  _evType       = '4w';
  bool    _loading      = false;
  String  _loadingStep  = '';
  String? _photoError;
  String? _apiError;
  String? _aiImageUrl;
  bool    _telugu       = false;

  _S get s => _telugu ? _S.te : _S.en;

  @override
  void initState() {
    super.initState();
    _telugu = widget.telugu;
  }

  @override
  void dispose() {
    _areaCntrl.dispose();
    _billCtrl.dispose();
    super.dispose();
  }

  // ── Photo picking ──────────────────────────────────────────────────────────

  Future<void> _pickPhoto(ImageSource source) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (xFile != null) {
      setState(() { _photo = File(xFile.path); _photoError = null; });
    }
  }

  void _showSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            _SheetOption(
              icon: Icons.camera_alt_rounded,
              color: _C.saffron,
              label: s.takePhoto,
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
            _SheetOption(
              icon: Icons.photo_library_rounded,
              color: _C.green,
              label: s.chooseGallery,
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    // Validate photo separately (outside Form)
    if (_photo == null) {
      setState(() => _photoError = s.photoRequired);
      return;
    }
    setState(() => _photoError = null);

    if (!_formKey.currentState!.validate()) return;

    setState(() { _loading = true; _apiError = null; _loadingStep = s.stepUpload; });

    try {
      // Step 1: upload photo
      final formData = FormData.fromMap({
        'Photo': await MultipartFile.fromFile(
          _photo!.path,
          filename: 'roof_photo.jpg',
          contentType: DioMediaType('image', 'jpeg'),
        ),
      });
      final scanRes = await apiService.post(
        ApiEndpoints.roofScan,
        data: formData,
      );
      final scanId = scanRes.data['scanId'] as String;

      // Step 2: calculate estimate
      setState(() => _loadingStep = s.stepEstimate);
      final estRes = await apiService.post(
        ApiEndpoints.roofEstimate(scanId),
        data: {
          'usableAreaSqFt': double.parse(_areaCntrl.text.trim()),
          'monthlyElectricityBill': double.parse(_billCtrl.text.trim()),
          'hasEV': _hasEV,
          'evType': _hasEV ? _evType : 'none',
        },
      );
      final estimate = estRes.data as Map<String, dynamic>;
      final panelCount = estimate['panelCount'] as int;
      final systemSizeKw = (estimate['systemSizeKw'] as num).toDouble();

      // Step 3: generate AI roof visualisation (non-blocking — failure is silent)
      setState(() => _loadingStep = s.stepVisualize);
      String? aiImageUrl;
      try {
        aiImageUrl = await openAIService.generateRoofVisualization(
          panelCount: panelCount,
          systemSizeKw: systemSizeKw,
        );
        if (mounted) setState(() => _aiImageUrl = aiImageUrl);
      } catch (_) {
        // Visualisation is best-effort; proceed without it if DALL-E fails.
      }

      if (!mounted) return;
      Navigator.pushNamed(
        context,
        '/scan/result',
        arguments: {
          'scanId': scanId,
          'estimate': estimate,
          'aiImageUrl': aiImageUrl,
          'localPhotoPath': _photo!.path,
        },
      );
    } catch (e) {
      final msg = e is DioException
          ? (e.response?.data is Map &&
                  (e.response!.data as Map).containsKey('message')
              ? e.response!.data['message'] as String
              : e.message ?? 'Upload failed')
          : e.toString();
      setState(() => _apiError = msg);
    } finally {
      if (mounted) setState(() { _loading = false; _loadingStep = ''; });
    }
  }

  // ── Widget helpers ─────────────────────────────────────────────────────────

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

  // ── Photo section ──────────────────────────────────────────────────────────

  Widget _photoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(s.photoSection),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _showSourceSheet,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            height: _photo != null ? 200 : 140,
            decoration: BoxDecoration(
              color: _C.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _photoError != null
                    ? _C.error
                    : _photo != null
                        ? _C.saffron.withOpacity(0.5)
                        : Colors.white.withOpacity(0.08),
                width: _photo != null ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: _photo != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_photo!, fit: BoxFit.cover),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.65),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.edit_rounded,
                                  color: Colors.white, size: 14),
                              const SizedBox(width: 4),
                              Text(s.changePhoto,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_rounded,
                          color: _photoError != null
                              ? _C.error
                              : _C.saffron,
                          size: 36),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _SourceChip(
                              icon: Icons.camera_alt_rounded,
                              label: s.takePhoto,
                              color: _C.saffron),
                          const SizedBox(width: 10),
                          _SourceChip(
                              icon: Icons.photo_library_rounded,
                              label: s.chooseGallery,
                              color: _C.green),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
        if (_photoError != null) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(_photoError!,
                style: const TextStyle(color: _C.error, fontSize: 12)),
          ),
        ],
      ],
    );
  }

  // ── EV section ─────────────────────────────────────────────────────────────

  Widget _evSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(s.evSection),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: _C.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.electric_bolt_rounded,
                        color: _C.saffron, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(s.evToggle,
                          style: const TextStyle(
                              color: _C.textPrim, fontSize: 15)),
                    ),
                    Switch(
                      value: _hasEV,
                      onChanged: (v) => setState(() => _hasEV = v),
                      activeColor: _C.saffron,
                      inactiveTrackColor: Colors.white12,
                    ),
                  ],
                ),
              ),
              if (_hasEV) ...[
                Divider(
                    color: Colors.white.withOpacity(0.06), height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.evType,
                          style: const TextStyle(
                              color: _C.textSec, fontSize: 13)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _EvTypeChip(
                            label: s.evTwo,
                            selected: _evType == '2w',
                            onTap: () => setState(() => _evType = '2w'),
                          ),
                          const SizedBox(width: 10),
                          _EvTypeChip(
                            label: s.evFour,
                            selected: _evType == '4w',
                            onTap: () => setState(() => _evType = '4w'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Error banner ───────────────────────────────────────────────────────────

  Widget _errorBanner() {
    if (_apiError == null) return const SizedBox.shrink();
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
            child: Text(_apiError!,
                style: const TextStyle(color: _C.error, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  // ── Submit button ──────────────────────────────────────────────────────────

  Widget _submitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: _loading ? null : _submit,
        icon: const Icon(Icons.wb_sunny_rounded, size: 20),
        label: Text(
          s.submitBtn,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _C.saffron,
          foregroundColor: Colors.black,
          disabledBackgroundColor: _C.saffron.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
      ),
    );
  }

  // ── Loading overlay ────────────────────────────────────────────────────────

  Widget _loadingOverlay() {
    if (!_loading) return const SizedBox.shrink();
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.65),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 52,
              height: 52,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: _C.saffron,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _loadingStep,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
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
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: () => setState(() => _telugu = !_telugu),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _C.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: _C.saffron.withOpacity(0.4)),
                    ),
                    child: Text(
                      _telugu ? 'EN' : 'తె',
                      style: const TextStyle(
                          color: _C.saffron,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _photoSection(),
                  const SizedBox(height: 28),
                  _SectionLabel(s.roofArea),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _areaCntrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                        color: _C.textPrim, fontSize: 16),
                    decoration: _fieldDecor(
                        s.roofArea, s.roofAreaHint, Icons.roofing_rounded),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return s.roofAreaRequired;
                      }
                      final n = double.tryParse(v.trim());
                      if (n == null || n <= 0) return s.roofAreaInvalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _SectionLabel(s.monthlyBill),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _billCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true),
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                        color: _C.textPrim, fontSize: 16),
                    decoration: _fieldDecor(
                        s.monthlyBill,
                        s.monthlyBillHint,
                        Icons.currency_rupee_rounded),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return s.billRequired;
                      }
                      final n = double.tryParse(v.trim());
                      if (n == null || n <= 0) return s.billInvalid;
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  _evSection(),
                  const SizedBox(height: 28),
                  _errorBanner(),
                  if (_apiError != null) const SizedBox(height: 16),
                  _submitButton(),
                ],
              ),
            ),
          ),
        ),
        _loadingOverlay(),
      ],
    );
  }
}

// ── Small reusable widgets ────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: _C.textSec,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _SourceChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _SheetOption(
      {required this.icon,
      required this.color,
      required this.label,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label,
          style: const TextStyle(
              color: _C.textPrim,
              fontWeight: FontWeight.w600,
              fontSize: 15)),
    );
  }
}

class _EvTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _EvTypeChip(
      {required this.label,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? _C.saffron.withOpacity(0.15)
                : Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? _C.saffron
                  : Colors.white.withOpacity(0.08),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? _C.saffron : _C.textSec,
                fontWeight: selected
                    ? FontWeight.bold
                    : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
