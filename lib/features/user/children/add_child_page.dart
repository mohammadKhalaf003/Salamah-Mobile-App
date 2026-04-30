import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import '../../../core/api_service.dart';
import '../../../core/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy        = Color(0xFF1A3A5C);
  static const navyMid     = Color(0xFF2D5480);
  static const steel       = Color(0xFF4A7BA8);
  static const accent      = Color(0xFFFF6A2B);
  static const accentLight = Color(0xFFFFF0E8);
  static const fieldBg     = Color(0xFFF0F6FF);
  static const fieldBorder = Color(0xFFCCDEF5);
  static const focusBorder = Color(0xFF4A90D9);
  static const divider     = Color(0xFFE8F0FA);
  static const green       = Color(0xFF27AE60);
  static const greenBg     = Color(0xFFF0FFF4);
  static const greenBorder = Color(0xFFB2DFCC);
  static const red         = Color(0xFFE53E3E);
  // static const redBg       = Color(0xFFFFF5F5);
  // static const redBorder   = Color(0xFFFEB2B2);
  static const blue        = Color(0xFF3498DB);
  static const blueBg      = Color(0xFFF0F9FF);
  static const blueBorder  = Color(0xFF7DD3FC);
}

// ─────────────────────────────────────────────
// Background painter
// ─────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;
    void blob(Offset c, double r, Color col, double op) {
      canvas.drawCircle(c, r, Paint()
        ..shader = RadialGradient(colors: [
          col.withOpacity(op), col.withOpacity(0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
    blob(Offset(w * .88 + math.sin(t * math.pi * 2) * 18, h * .08), w * .5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w * .08 + math.cos(t * math.pi * 2 + 1.3) * 14, h * .82), w * .55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w * .5, h * .40 + math.sin(t * math.pi * 2 + 2) * 10), w * .28, const Color(0xFFD4CCFF), .32);
  }
  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

class _AnimatedBg extends StatefulWidget {
  const _AnimatedBg();
  @override
  State<_AnimatedBg> createState() => _AnimatedBgState();
}
class _AnimatedBgState extends State<_AnimatedBg> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctrl,
    builder: (context, child) => CustomPaint(
      painter: _BgPainter(_ctrl.value),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFEEF5FF), Color(0xFFF5F9FF), Color(0xFFEDF4FF), Color(0xFFF8F6FF)],
            stops: [0, .35, .70, 1],
          ),
        ),
      ),
    ),
  );
}

class _CameraFill extends StatelessWidget {
  final CameraController controller;
  const _CameraFill({required this.controller});
  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) return const SizedBox.shrink();
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * controller.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;
    return Transform.scale(scale: scale, child: Center(child: CameraPreview(controller)));
  }
}

// ─────────────────────────────────────────────
// Add Child Page
// ─────────────────────────────────────────────
class AddChildPage extends StatefulWidget {
  const AddChildPage({super.key});
  @override
  State<AddChildPage> createState() => _AddChildPageState();
}

class _AddChildPageState extends State<AddChildPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;

  bool _useCamera     = false;
  bool _imageCaptured = false;
  String? _imageBase64; // الصورة كـ base64 للإرسال للـ API
  CameraController? _camCtrl;
  bool _camReady      = false;
  bool _capturing     = false;

  final _nameCtrl        = TextEditingController();
  final _nationalIdCtrl  = TextEditingController();
  final _emailCtrl       = TextEditingController();
  final _mobileCtrl      = TextEditingController();
  final _nationalityCtrl = TextEditingController(text: 'Jordanian');
  final _dobCtrl         = TextEditingController();
  final _addressCtrl     = TextEditingController();
  final _allergiesCtrl   = TextEditingController(text: 'None');
  final _chronicCtrl     = TextEditingController(text: 'None');
  final _malignantCtrl   = TextEditingController(text: 'None');
  final _emergencyCtrl   = TextEditingController();
  final _notesCtrl       = TextEditingController();

  String _gender    = 'Male';
  String _bloodType = '';
  bool   _isSaving  = false;
  final _picker     = ImagePicker();

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))..forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _camCtrl?.dispose();
    for (final c in [_nameCtrl, _nationalIdCtrl, _emailCtrl, _mobileCtrl,
      _nationalityCtrl, _dobCtrl, _addressCtrl, _allergiesCtrl,
      _chronicCtrl, _malignantCtrl, _emergencyCtrl, _notesCtrl]) { c.dispose(); }
    super.dispose();
  }

  // ── Camera ─────────────────────────────────────────────────────────────────
  Future<void> _startCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(cam, ResolutionPreset.medium,
          enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await ctrl.initialize();
      if (!mounted) return;
      await _camCtrl?.dispose();
      setState(() { _camCtrl = ctrl; _camReady = true; _useCamera = true; });
    } catch (e) {
      _snack('Camera access denied.', _C.red);
    }
  }

  Future<void> _capture() async {
    if (_camCtrl == null || !_camReady || _capturing) return;
    setState(() => _capturing = true);
    try {
      final file = await _camCtrl!.takePicture();
      final bytes = await File(file.path).readAsBytes();
      final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      await _camCtrl?.dispose();
      setState(() {
        _camCtrl = null; _camReady = false; _capturing = false;
        _imageCaptured = true; _useCamera = false;
        _imageBase64 = base64Str;
      });
    } catch (e) {
      setState(() => _capturing = false);
      _snack('Failed to capture photo.', _C.red);
    }
  }

  void _stopCamera() {
    _camCtrl?.dispose();
    _camCtrl = null; _camReady = false;
    setState(() => _useCamera = false);
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(
          source: ImageSource.gallery, imageQuality: 85, maxWidth: 1024);
      if (file == null) return;
      final bytes = await File(file.path).readAsBytes();
      final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      setState(() { _imageCaptured = true; _imageBase64 = base64Str; });
    } catch (e) {
      _snack('Could not open gallery.', _C.red);
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _submit() async {
    if (!_imageCaptured || _imageBase64 == null) {
      _snack('A face photo is required.', _C.red); return;
    }
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Full name is required.', _C.red); return;
    }
    if (_nationalIdCtrl.text.trim().isEmpty) {
      _snack('National ID is required.', _C.red); return;
    }
    if (_dobCtrl.text.trim().isEmpty) {
      _snack('Date of birth is required.', _C.red); return;
    }
    if (_bloodType.isEmpty) {
      _snack('Blood type is required.', _C.red); return;
    }
    if (_emergencyCtrl.text.trim().isEmpty) {
      _snack('Emergency contact is required.', _C.red); return;
    }

    // فحص منطق العمر مع الوالد
    final auth = context.read<AuthProvider>();
    if (auth.session?.birthdate.isNotEmpty == true) {
      final parentDob = DateTime.tryParse(auth.session!.birthdate);
      final childDob  = DateTime.tryParse(_dobCtrl.text.trim());
      if (parentDob != null && childDob != null) {
        final diff = (childDob.difference(parentDob).inDays / 365.25);
        if (diff < 15) {
          _snack('Parent must be at least 15 years older than the child.', _C.red);
          return;
        }
      }
    }

    setState(() => _isSaving = true);

    try {

      await ApiService.instance.postAuth('/user/children', {
        'fullname'       : _nameCtrl.text.trim().toUpperCase(),
        'nationalityid'  : _nationalIdCtrl.text.trim(),
        'birthdate'      : _dobCtrl.text.trim(),
        'gender'         : _gender,
        'nationality'    : _nationalityCtrl.text.trim(),
        'address'        : _addressCtrl.text.trim(),
        'emergencyphone' : _emergencyCtrl.text.trim(),
        'email'          : _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
        'bloodtype'      : _bloodType,
        'allergies'      : _allergiesCtrl.text.trim(),
        'chronicdiseases': _chronicCtrl.text.trim(),
        'malignanthistory': _malignantCtrl.text.trim(),
        'notes'          : _notesCtrl.text.trim(),
        'image_base64': _imageBase64,
        });

      if (mounted) {
        setState(() => _isSaving = false);
        _showSuccessSheet();
      }

    } on ApiException catch (e) {
      setState(() => _isSaving = false);
      _snack(e.message, _C.red);
    }
  }

  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent, isDismissible: false,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 64, height: 64,
            decoration: BoxDecoration(color: _C.greenBg, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 32, color: _C.green)),
          const SizedBox(height: 16),
          Text('Child Registered!', style: TextStyle(
              color: _C.navy, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('${_nameCtrl.text} has been registered and Face ID encoded.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              Navigator.pop(context, true); // true = تم إضافة طفل
            },
            child: Container(
              width: double.infinity, height: 52,
              decoration: BoxDecoration(color: _C.accent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: _C.accent.withOpacity(.38),
                  blurRadius: 16, offset: const Offset(0, 6))]),
              alignment: Alignment.center,
              child: const Text('Done', style: TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16), duration: const Duration(seconds: 3),
    ));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: DateTime(2010),
      firstDate: DateTime(1920), lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _C.accent, onPrimary: Colors.white)),
        child: child!),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text = '${picked.year}-${picked.month.toString().padLeft(2,'0')}-'
            '${picked.day.toString().padLeft(2,'0')}';
      });
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        if (_capturing)
          Positioned.fill(child: IgnorePointer(
              child: Container(color: Colors.white.withOpacity(.55)))),
        SafeArea(child: Column(children: [
          _buildNav(),
          Expanded(child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
            child: FadeTransition(
              opacity: CurvedAnimation(parent: _enterCtrl,
                  curve: const Interval(.1, .7, curve: Curves.easeOut)),
              child: Column(children: [
                _buildHero(),
                const SizedBox(height: 14),
                _buildPhotoSection(),
                const SizedBox(height: 14),
                _buildCard(icon: Icons.child_care_rounded, iconColor: _C.navyMid,
                  title: 'Personal Information',
                  child: Column(children: [
                    _f('FULL NAME *', _nameCtrl, icon: Icons.badge_outlined, hint: 'As in Passport'),
                    _gap,
                    _f('NATIONAL ID / PASSPORT *', _nationalIdCtrl,
                        icon: Icons.fingerprint_rounded, keyboardType: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)]),
                    _gap,
                    _f('EMAIL (OPTIONAL)', _emailCtrl, icon: Icons.mail_outline_rounded,
                        hint: 'Personal email if available', keyboardType: TextInputType.emailAddress),
                    _gap,
                    _f('MOBILE (OPTIONAL)', _mobileCtrl, icon: Icons.phone_outlined,
                        hint: 'Personal mobile if available', keyboardType: TextInputType.phone),
                    _gap,
                    _dd('GENDER', value: _gender, items: const ['Male', 'Female'],
                        icon: Icons.person_outline_rounded,
                        onChanged: (v) => setState(() => _gender = v!)),
                    _gap,
                    _datePicker(),
                    _gap,
                    _f('NATIONALITY', _nationalityCtrl, icon: Icons.public_outlined),
                    _gap,
                    _dd('BLOOD TYPE *', value: _bloodType.isEmpty ? null : _bloodType,
                        hint: 'Select blood type',
                        items: const ['Unknown','A+','A-','B+','B-','O+','O-','AB+','AB-'],
                        icon: Icons.bloodtype_outlined,
                        onChanged: (v) => setState(() => _bloodType = v ?? '')),
                    _gap,
                    _f('HOME ADDRESS', _addressCtrl, icon: Icons.location_on_outlined,
                        hint: 'City, Street, Building...'),
                  ]),
                ),
                const SizedBox(height: 14),
                _buildCard(icon: Icons.medical_information_outlined, iconColor: _C.red,
                  title: 'Medical Information',
                  child: Column(children: [
                    _ta('ALLERGIES', _allergiesCtrl, icon: Icons.warning_amber_rounded, hint: 'e.g. Penicillin, Nuts'),
                    _gap,
                    _ta('CHRONIC DISEASES', _chronicCtrl, icon: Icons.monitor_heart_outlined, hint: 'e.g. Diabetes, Asthma'),
                    _gap,
                    _f('MALIGNANT HISTORY', _malignantCtrl, icon: Icons.biotech_outlined, hint: 'None'),
                    _gap,
                    _f('EMERGENCY CONTACT *', _emergencyCtrl, icon: Icons.contact_phone_outlined,
                        hint: '07XXXXXXXX', keyboardType: TextInputType.phone),
                    _gap,
                    _ta('NOTES (VISIBLE TO PARAMEDICS)', _notesCtrl,
                        icon: Icons.notes_rounded, hint: 'Any special medical instructions...', maxLines: 3),
                  ]),
                ),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: _isSaving ? null : _submit,
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: _isSaving ? _C.accent.withOpacity(.75) : _C.accent,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(color: _C.accent.withOpacity(.38),
                          blurRadius: 20, offset: const Offset(0, 8))]),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _isSaving
                          ? const SizedBox(key: ValueKey('ld'), width: 22, height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation(Colors.white)))
                          : const Row(key: ValueKey('btn'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.verified_user_outlined, color: Colors.white, size: 20),
                                SizedBox(width: 10),
                                Text('Register & Secure Profile', style: TextStyle(
                                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                              ]),
                    ),
                  ),
                ),
              ]),
            ),
          )),
        ])),
      ]),
    );
  }

  static const _gap = SizedBox(height: 12);

  Widget _buildNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.08),
            blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(width: 34, height: 34,
            decoration: BoxDecoration(color: _C.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _C.fieldBorder)),
            child: Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: _C.navyMid)),
        ),
        const SizedBox(width: 12),
        Container(width: 32, height: 32,
          decoration: BoxDecoration(color: _C.accent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: _C.accent.withOpacity(.30), blurRadius: 8, offset: const Offset(0, 3))]),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17))),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Register Dependent', style: TextStyle(color: _C.navy, fontWeight: FontWeight.w800, fontSize: 14)),
            Text('Face ID + Medical Profile', style: TextStyle(color: _C.steel, fontSize: 11)),
          ],
        )),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _imageCaptured ? _C.greenBg : _C.accentLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _imageCaptured ? _C.greenBorder : _C.accent.withOpacity(.30))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(_imageCaptured ? Icons.check_circle_outline : Icons.camera_outlined,
                size: 12, color: _imageCaptured ? _C.green : _C.accent),
            const SizedBox(width: 5),
            Text(_imageCaptured ? 'Photo Ready' : 'No Photo',
                style: TextStyle(color: _imageCaptured ? _C.green : _C.accent,
                    fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildHero() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1A3A5C), Color(0xFF2D5480)]),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: _C.navy.withOpacity(.25), blurRadius: 18, offset: const Offset(0, 6))]),
      child: Row(children: [
        Container(width: 46, height: 46,
          decoration: BoxDecoration(color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(.20))),
          child: const Icon(Icons.child_care_rounded, size: 24, color: Colors.white)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Register New Dependent', style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text('Provide a face photo and medical details for emergency ID.',
              style: TextStyle(color: Colors.white.withOpacity(.65), fontSize: 12)),
        ])),
      ]),
    );
  }

  Widget _buildPhotoSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _imageCaptured ? _C.greenBorder : _C.fieldBorder,
            width: _imageCaptured ? 1.5 : 1.0),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.07),
            blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(color: _C.fieldBg.withOpacity(.55),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(children: [
            Container(width: 30, height: 30,
              decoration: BoxDecoration(color: _C.accent.withOpacity(.12),
                  borderRadius: BorderRadius.circular(9)),
              child: Icon(Icons.face_outlined, size: 15, color: _C.accent)),
            const SizedBox(width: 10),
            Text('Face Photo *', style: TextStyle(color: _C.navy, fontSize: 14, fontWeight: FontWeight.w700)),
            const Spacer(),
            if (_imageCaptured)
              Row(children: [
                Icon(Icons.check_circle_rounded, size: 13, color: _C.green),
                const SizedBox(width: 4),
                Text('Captured', style: TextStyle(color: _C.green, fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
          ]),
        ),
        Divider(color: _C.divider, height: 1),
        Padding(padding: const EdgeInsets.all(16),
            child: _useCamera ? _buildCameraView() : _buildPreviewView()),
        Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Row(children: [
            Icon(Icons.info_outline_rounded, size: 12, color: _C.steel),
            const SizedBox(width: 5),
            Expanded(child: Text(
              'A clear face photo is required for the AI Emergency System.',
              style: TextStyle(color: _C.steel, fontSize: 11))),
          ]),
        ),
      ]),
    );
  }

  Widget _buildPreviewView() {
    return Column(children: [
      Container(
        width: double.infinity, height: 130,
        decoration: BoxDecoration(
          color: _imageCaptured ? _C.greenBg : _C.fieldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _imageCaptured ? _C.greenBorder : _C.accent.withOpacity(.35), width: 1.5)),
        child: _imageCaptured
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.face_retouching_natural_outlined, size: 44, color: _C.green),
                const SizedBox(height: 8),
                Text('Face photo captured', style: TextStyle(color: _C.green, fontSize: 13, fontWeight: FontWeight.w600)),
              ])
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_a_photo_outlined, size: 36, color: _C.steel.withOpacity(.35)),
                const SizedBox(height: 8),
                Text('No photo yet', style: TextStyle(color: _C.steel.withOpacity(.50), fontSize: 13)),
              ]),
      ),
      const SizedBox(height: 14),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _photoBtn(icon: Icons.camera_alt_rounded, label: 'Live Camera',
            color: _C.blue, bg: _C.blueBg, border: _C.blueBorder, onTap: _startCamera),
        _photoBtn(icon: Icons.upload_file_outlined, label: 'Upload Photo',
            color: _C.navyMid, bg: _C.fieldBg, border: _C.fieldBorder, onTap: _pickImage),
        if (_imageCaptured)
          _photoBtn(icon: Icons.refresh_rounded, label: 'Retake',
              color: _C.accent, bg: _C.accentLight, border: _C.accent.withOpacity(.25),
              onTap: () => setState(() { _imageCaptured = false; _imageBase64 = null; })),
      ]),
    ]);
  }

  Widget _photoBtn({required IconData icon, required String label,
      required Color color, required Color bg, required Color border, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _buildCameraView() {
    return Column(children: [
      AspectRatio(
        aspectRatio: 3 / 4,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: Colors.black,
            child: (_camReady && _camCtrl != null)
                ? _CameraFill(controller: _camCtrl!)
                : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const CircularProgressIndicator(strokeWidth: 2, color: Colors.white38),
                    const SizedBox(height: 12),
                    Text('Starting camera...', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ])),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        GestureDetector(
          onTap: _capturing ? null : _capture,
          child: Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: _C.accent, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: _C.accent.withOpacity(.40), blurRadius: 16, offset: const Offset(0, 6))]),
            child: _capturing
                ? const Center(child: SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white))))
                : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 26),
          ),
        ),
        const SizedBox(width: 20),
        GestureDetector(
          onTap: _stopCamera,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(color: _C.fieldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _C.fieldBorder)),
            child: Text('Cancel', style: TextStyle(color: _C.navyMid, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    ]);
  }

  Widget _buildCard({required IconData icon, required Color iconColor,
      required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.07),
            blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(color: _C.fieldBg.withOpacity(.55),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(children: [
            Container(width: 30, height: 30,
              decoration: BoxDecoration(color: iconColor.withOpacity(.12),
                  borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, size: 15, color: iconColor)),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(color: _C.navy, fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
        Divider(color: _C.divider, height: 1),
        Padding(padding: const EdgeInsets.all(16), child: child),
      ]),
    );
  }

  Widget _f(String label, TextEditingController ctrl, {
    IconData? icon, String? hint, TextInputType? keyboardType, List<TextInputFormatter>? formatters,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(color: _C.fieldBg,
            borderRadius: BorderRadius.circular(13), border: Border.all(color: _C.fieldBorder)),
        child: TextField(
          controller: ctrl, keyboardType: keyboardType, inputFormatters: formatters,
          style: TextStyle(fontSize: 14, color: _C.navy, fontWeight: FontWeight.w500),
          cursorColor: _C.focusBorder,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _C.steel.withOpacity(.45), fontSize: 13),
            prefixIcon: icon != null ? Padding(padding: const EdgeInsets.only(left: 12, right: 8),
                child: Icon(icon, size: 16, color: _C.steel)) : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none,
          ),
        ),
      ),
    ]);
  }

  Widget _ta(String label, TextEditingController ctrl, {
    IconData? icon, String? hint, int maxLines = 2,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(color: _C.fieldBg,
            borderRadius: BorderRadius.circular(13), border: Border.all(color: _C.fieldBorder)),
        child: TextField(
          controller: ctrl, maxLines: maxLines,
          style: TextStyle(fontSize: 14, color: _C.navy, fontWeight: FontWeight.w500),
          cursorColor: _C.focusBorder,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _C.steel.withOpacity(.45), fontSize: 13),
            prefixIcon: icon != null ? Padding(padding: const EdgeInsets.only(left: 12, right: 8, top: 4),
                child: Icon(icon, size: 16, color: _C.steel)) : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none,
          ),
        ),
      ),
    ]);
  }

  Widget _datePicker() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('DATE OF BIRTH *', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      GestureDetector(
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(color: _C.fieldBg, borderRadius: BorderRadius.circular(13),
              border: Border.all(color: _C.fieldBorder)),
          child: Row(children: [
            Icon(Icons.calendar_today_outlined, size: 15, color: _C.steel),
            const SizedBox(width: 8),
            Expanded(child: Text(_dobCtrl.text.isEmpty ? 'Select date' : _dobCtrl.text,
              style: TextStyle(fontSize: 14,
                color: _dobCtrl.text.isEmpty ? _C.steel.withOpacity(.45) : _C.navy,
                fontWeight: FontWeight.w500))),
            Icon(Icons.arrow_drop_down_rounded, size: 20, color: _C.steel),
          ]),
        ),
      ),
    ]);
  }

  Widget _dd(String label, {required String? value, required List<String> items,
      String? hint, required ValueChanged<String?> onChanged, IconData? icon}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value, onChanged: onChanged,
        hint: hint != null ? Text(hint, style: TextStyle(color: _C.steel.withOpacity(.45), fontSize: 13)) : null,
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          prefixIcon: icon != null ? Padding(padding: const EdgeInsets.only(left: 12, right: 8),
              child: Icon(icon, size: 16, color: _C.steel)) : null,
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          filled: true, fillColor: _C.fieldBg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.focusBorder, width: 1.5)),
        ),
        items: items.map((e) => DropdownMenuItem(value: e,
            child: Text(e, style: TextStyle(fontSize: 14, color: _C.navy)))).toList(),
      ),
    ]);
  }
}