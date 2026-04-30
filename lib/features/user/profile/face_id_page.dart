import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import '../../../core/api_service.dart';
import '../../../core/auth_provider.dart';
import '../../../shared/app_language.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:provider/provider.dart';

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
  static const green       = Color(0xFF27AE60);
  static const greenBg     = Color(0xFFF0FFF4);
  static const greenBorder = Color(0xFFB2DFCC);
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
    blob(Offset(w*.88+math.sin(t*math.pi*2)*18, h*.08), w*.5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w*.08+math.cos(t*math.pi*2+1.3)*14, h*.82), w*.55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w*.5, h*.40+math.sin(t*math.pi*2+2)*10), w*.28, const Color(0xFFD4CCFF), .32);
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
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFFEEF5FF), Color(0xFFF5F9FF), Color(0xFFEDF4FF), Color(0xFFF8F6FF)],
            stops: [0, .35, .70, 1]),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────
// Oval face guide painter
// ─────────────────────────────────────────────
class _OvalGuidePainter extends CustomPainter {
  final double pulse;
  final Color color;
  final bool captured;

  _OvalGuidePainter({required this.pulse, required this.color, required this.captured});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * .47;
    final rw = size.width * .40;
    final rh = size.height * .44;
    final oval = Rect.fromCenter(center: Offset(cx, cy), width: rw * 2, height: rh * 2);

    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addOval(oval)
        ..fillType = PathFillType.evenOdd,
      Paint()..color = const Color(0xFFEEF5FF).withOpacity(.72),
    );

    canvas.drawOval(oval, Paint()
      ..color = color.withOpacity(.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 + pulse * 1.4);

    canvas.drawOval(oval, Paint()
      ..color = color.withOpacity(.14 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12 + pulse * 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));

    final bp = Paint()
      ..color = color ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0 ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 - math.pi / 4;
      final ax = cx + rw * math.cos(angle);
      final ay = cy + rh * math.sin(angle) * (rh / rw);
      canvas.drawArc(Rect.fromCenter(center: Offset(ax, ay), width: 28, height: 28),
          angle - .32, .64, false, bp);
    }

    if (!captured) {
      final lineY = cy - rh + rh * 2 * ((pulse + 1) / 2);
      if (lineY > cy - rh && lineY < cy + rh) {
        canvas.drawLine(Offset(cx - rw + 16, lineY), Offset(cx + rw - 16, lineY),
          Paint()..color = color.withOpacity(.50)..strokeWidth = 1.5);
      }
    }
  }

  @override
  bool shouldRepaint(_OvalGuidePainter old) =>
      old.pulse != pulse || old.color != color || old.captured != captured;
}

// ─────────────────────────────────────────────
// Camera fill
// ─────────────────────────────────────────────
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
// Face ID Page
// ─────────────────────────────────────────────
class FaceIdPage extends StatefulWidget {
  final String userName;
  final int? childId;
  const FaceIdPage({super.key, this.userName = '', this.childId});
  @override
  State<FaceIdPage> createState() => _FaceIdPageState();
}

class _FaceIdPageState extends State<FaceIdPage> with TickerProviderStateMixin {

  late final AnimationController _bgCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _enterCtrl;
  late final AnimationController _successCtrl;

  CameraController? _camCtrl;
  bool _camReady   = false;
  bool _usingFront = true;
  bool _capturing  = false;
  bool _captured   = false;
  bool _uploading  = false;

  // الصورة المحفوظة بعد الـ capture
  String? _capturedImageBase64;

  int _step = 0;      // 0=position, 1=captured, 2=done
  int _hintState = 0;
  String? _serverError;
  

  String get _displayHint {
  final s = context.s;
  switch (_hintState) {
    case 0: return s.positionFace; 
    case 1: return s.holdStill; 
    case 2: return s.faceCaptured; 
    case 3: return s.registeringFace; 
    case 4: return s.t('Capture failed. Try again.', 'فشل الالتقاط، حاول مرة أخرى');
    case 5: return s.t('Image selected from gallery!', 'تم اختيار الصورة من المعرض!');
    default: return s.positionFace;
  }
}

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark));

    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    _successCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    

    _initCamera(front: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
  }

  @override
  void dispose() {
    _camCtrl?.dispose();
    _bgCtrl.dispose(); _pulseCtrl.dispose();
    _enterCtrl.dispose(); _successCtrl.dispose();
    super.dispose();
  }

  // ── Camera ─────────────────────────────────────────────────────────────────
  Future<void> _initCamera({bool front = true}) async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == (front ? CameraLensDirection.front : CameraLensDirection.back),
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(cam, ResolutionPreset.high,
          enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await ctrl.initialize();
      if (!mounted) return;
      await _camCtrl?.dispose();
      setState(() { _camCtrl = ctrl; _camReady = true; _usingFront = front; });
    } catch (e) {
      if (mounted) setState(() { _hintState = 4; _serverError = 'Camera error'; });
    }
  }

  // ── Capture ────────────────────────────────────────────────────────────────
  Future<void> _capture() async {
    if (_camCtrl == null || !_camReady || _capturing) return;
    setState(() { _capturing = true; _hintState = 1; });

    try {
      final file = await _camCtrl!.takePicture();
      final bytes = await File(file.path).readAsBytes();
      _capturedImageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      if (!mounted) return;
      setState(() {
        _capturing = false; _captured = true;
        _step = 1;
        _hintState = 2;
      });
      _successCtrl.forward();
    } catch (e) {
      setState(() { _capturing = false; _hintState = 4; _serverError = 'Capture failed'; });
    }
  }

  // ── Retake ─────────────────────────────────────────────────────────────────
  void _retake() {
    _successCtrl.reset();
    _capturedImageBase64 = null;
    setState(() { _captured = false; 
    context.s.t('Capture failed. Try again.', 'فشل الالتقاط، حاول مرة أخرى');
     _step = 0;
    _hintState = 0; });
  }

  final _picker = ImagePicker();

  Future<void> _pickFromGallery() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (file == null) return;
      
      final bytes = await File(file.path).readAsBytes();
      setState(() {
        _capturedImageBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        _captured = true;
        _step = 1;
        _hintState = 5;
      });
      _successCtrl.forward();
    } catch (e) {
      _snack('Could not open gallery.', _C.accent);
    }
  }

  // ── Save — API call ────────────────────────────────────────────────────────
  Future<void> _save() async {
    if (_capturedImageBase64 == null) {
      _snack('No image captured. Please try again.', _C.accent); return;
    }

    setState(() { _uploading = true; _hintState = 3; });

    try {
      // التعديل: اختيار المسار بناءً على وجود معرف الطفل
      final String endpoint = widget.childId != null 
          ? '/face/child/register?child_id=${widget.childId}' 
          : '/face/user/register';

      final res = await ApiService.instance.postAuth(endpoint, {
        'image_base64': _capturedImageBase64!,
      });

      // التعديل: تحديث الجلسة فقط إذا كان المسجل هو الأب (ولي الأمر)
      if (widget.childId == null && res['imageurl'] != null) {
        context.read<AuthProvider>().updateSession(imageUrl: res['imageurl']);
      }

      if (!mounted) return;
      setState(() { _uploading = false; _step = 2; });
      _showSuccessSheet();

    } on ApiException catch (e) {
      setState(() { _uploading = false; _hintState = 4; _serverError = e.message; });
      _snack(e.message, _C.accent);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  void _showSuccessSheet() {
    final s = context.s;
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
          Text(s.faceRegistered, style: TextStyle(
              color: _C.navy, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(s.secureNotice,
            textAlign: TextAlign.center, style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              Navigator.pop(context); // رجوع للصفحة السابقة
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

  Color get _ovalColor => _captured ? _C.green : _C.accent;

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        if (_capturing)
          Positioned.fill(child: IgnorePointer(
              child: Container(color: Colors.white.withOpacity(.55)))),
        SafeArea(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _enterCtrl,
                curve: const Interval(0, .6, curve: Curves.easeOut)),
            child: Column(children: [
              _buildNav(),
              Expanded(child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(children: [
                  const SizedBox(height: 14),
                  _buildSteps(),
                  const SizedBox(height: 14),
                  _buildCamera(),
                  const SizedBox(height: 14),
                  _buildHintCard(),
                  const SizedBox(height: 16),
                  _buildActions(),
                  const SizedBox(height: 30),
                ]),
              )),
            ]),
          ),
        ),
      ]),
    );
  }

  // ── Nav ────────────────────────────────────────────────────────────────────
  Widget _buildNav() {
    return Container(
      height: 60, margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14),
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
            Text(context.s.faceIdTitle, style: TextStyle(color: _C.navy, fontWeight: FontWeight.w800, fontSize: 14)),
            Text(context.s.faceIdSub, style: TextStyle(color: _C.steel, fontSize: 11)),
          ],
        )),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _captured ? _C.greenBg : _C.accentLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _captured ? _C.greenBorder : _C.accent.withOpacity(.30))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(_captured ? Icons.check_circle_outline_rounded : Icons.face_outlined,
                size: 12, color: _captured ? _C.green : _C.accent),
            const SizedBox(width: 5),
            Text(_captured ? context.s.t('Captured', 'تم الالتقاط') : context.s.t('Scanning', 'جاري المسح'),
                style: TextStyle(color: _captured ? _C.green : _C.accent,
                    fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildSteps() {
    final steps = [context.s.stepInfo, context.s.t('Capture', 'التقاط'), context.s.t('Register', 'تسجيل')];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          return Expanded(child: Container(height: 2,
              color: _step > i ~/ 2 ? _C.accent : _C.fieldBorder));
        }
        final idx = i ~/ 2;
        final done = _step > idx; final active = _step == idx;
        return Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: done ? _C.accent : (active ? _C.accentLight : _C.fieldBg),
              shape: BoxShape.circle,
              border: Border.all(
                color: (done || active) ? _C.accent : _C.fieldBorder, width: active ? 2 : 1.5),
              boxShadow: done || active ? [BoxShadow(color: _C.accent.withOpacity(0.25),
                  blurRadius: 8, offset: const Offset(0, 3))] : [],
            ),
            child: Center(child: done
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : Text('${idx + 1}', style: TextStyle(
                    color: active ? _C.accent : _C.steel,
                    fontSize: 13, fontWeight: FontWeight.w700))),
          ),
          const SizedBox(height: 4),
          Text(steps[idx], style: TextStyle(
            color: (done || active) ? _C.accent : _C.steel,
            fontSize: 10, fontWeight: FontWeight.w600)),
        ]);
      })),
    );
  }

  Widget _buildCamera() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: _captured ? _C.greenBorder : _C.fieldBorder,
              width: _captured ? 2.0 : 1.2),
            boxShadow: [BoxShadow(
              color: (_captured ? _C.green : const Color(0xFF3A6EA5)).withOpacity(.12),
              blurRadius: 28, offset: const Offset(0, 10))],
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(children: [
            if (_camReady && _camCtrl != null)
              Positioned.fill(child: _CameraFill(controller: _camCtrl!))
            else
              Positioned.fill(child: Container(
                decoration: const BoxDecoration(gradient: LinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                  colors: [Color(0xFFF0F6FF), Color(0xFFE8F0FF)])),
                child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.camera_alt_outlined, size: 44, color: _C.steel.withOpacity(.28)),
                  const SizedBox(height: 10),
                  Text('Starting camera...', style: TextStyle(
                      color: _C.steel.withOpacity(.45), fontSize: 13, fontWeight: FontWeight.w500)),
                ])),
              )),
            Positioned.fill(child: AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (context, child) => CustomPaint(
                painter: _OvalGuidePainter(pulse: _pulseCtrl.value,
                    color: _ovalColor, captured: _captured)),
            )),
            if (_captured)
              Positioned.fill(child: ScaleTransition(
                scale: CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut),
                child: Center(child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(color: _C.greenBg.withOpacity(.95),
                    shape: BoxShape.circle,
                    border: Border.all(color: _C.greenBorder, width: 2),
                    boxShadow: [BoxShadow(color: _C.green.withOpacity(.25),
                        blurRadius: 20, offset: const Offset(0, 6))]),
                  child: Icon(Icons.check_rounded, size: 36, color: _C.green),
                )),
              )),
            if (!_captured)
              Positioned(bottom: 20, left: 0, right: 0, child: Center(
                child: Text('Look straight ahead', style: TextStyle(
                  color: Colors.white.withOpacity(.80), fontSize: 13, fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black.withOpacity(.35), blurRadius: 6)])),
              )),
          ]),
        ),
      ),
    );
  }

  Widget _buildHintCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _captured ? _C.greenBg : Colors.white.withOpacity(.90),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _captured ? _C.greenBorder : _C.fieldBorder),
          boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.06),
              blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          Container(width: 38, height: 38,
            decoration: BoxDecoration(
              color: _captured ? _C.green.withOpacity(.12) : _C.accentLight,
              borderRadius: BorderRadius.circular(11)),
            child: Icon(
              _captured ? Icons.verified_user_outlined : Icons.face_retouching_natural_outlined,
              size: 19, color: _captured ? _C.green : _C.accent)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_captured ? 'Face Captured Successfully' : 'Face ID Setup',
                style: TextStyle(color: _captured ? _C.green : _C.navy,
                    fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(_displayHint, style: TextStyle(
                color: _captured ? _C.green.withOpacity(.80) : _C.steel,
                fontSize: 12, height: 1.4)),
          ])),
        ]),
      ),
    );
  }

  Widget _buildActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(children: [
        if (_step == 0) ...[
          // زر التصوير المباشر
          GestureDetector(
            onTap: (_camReady && !_capturing) ? _capture : null,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: _camReady ? _C.accent : _C.fieldBg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: _camReady ? [BoxShadow(color: _C.accent.withOpacity(.40),
                    blurRadius: 20, offset: const Offset(0, 8))] : [],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _capturing
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation(Colors.white)))
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.camera_alt_rounded, size: 20,
                              color: _camReady ? Colors.white : _C.steel),
                          const SizedBox(width: 10),
                          Text(context.s.captureBtn, style: TextStyle(
                              color: _camReady ? Colors.white : _C.steel,
                              fontSize: 15, fontWeight: FontWeight.w700)),
                        ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // زر الرفع من المعرض (بشكل منفصل وواضح)
          GestureDetector(
            onTap: _pickFromGallery,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: _C.fieldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _C.fieldBorder)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.photo_library_outlined, size: 18, color: _C.navyMid),
                const SizedBox(width: 8),
                Text(context.s.uploadGallery, style: TextStyle(
                    color: _C.navyMid, fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          // زر تبديل الكاميرا
          GestureDetector(
            onTap: () => _initCamera(front: !_usingFront),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.flip_camera_ios_outlined, size: 16, color: _C.steel),
                  const SizedBox(width: 6),
                  Text(context.s.switchCamera, style: TextStyle(
                      color: _C.steel, fontSize: 12, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
          ),
        ],
        if (_step == 1) ...[
          GestureDetector(
            onTap: _uploading ? null : _save,
            child: Container(
              height: 56,
              decoration: BoxDecoration(color: _C.accent,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: _C.accent.withOpacity(.40),
                    blurRadius: 20, offset: const Offset(0, 8))]),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _uploading
                      ? const SizedBox(key: ValueKey('up'), width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation(Colors.white)))
                      : Row(key: const ValueKey('save'), children: [
                          const Icon(Icons.verified_user_outlined, size: 20, color: Colors.white),
                          const SizedBox(width: 10),
                          // ✅ استخدم الترجمة بدون const
                          Text(context.s.myFaceId, style: const TextStyle(color: Colors.white,
                              fontSize: 15, fontWeight: FontWeight.w700)),
                        ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _retake,
            child: Container(
              height: 46,
              decoration: BoxDecoration(color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _C.fieldBorder)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.refresh_rounded, size: 16, color: _C.steel),
                const SizedBox(width: 8),
                Text(context.s.retakePhoto, style: TextStyle(
                    color: _C.navyMid, fontSize: 13, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ],

        const SizedBox(height: 16),
        _buildTips(),
      ]),
    );
  }

  Widget _buildTips() {
    final s = context.s;
    final tips = [
      (Icons.light_mode_outlined, s.tipLight),
      (Icons.remove_red_eye_outlined, s.tipDirect),
      (Icons.sentiment_neutral_outlined, s.tipNeutral),
      (Icons.stay_current_portrait_outlined, s.tipLevel),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.05),
            blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const  Row(children: [
          Icon(Icons.tips_and_updates_outlined, size: 14, color: _C.accent),
          const SizedBox(width: 6),
          Text('Tips for best results', style: TextStyle(color: _C.navy,
              fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        ...tips.map((t) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(children: [
            Icon(t.$1, size: 14, color: _C.steel),
            const SizedBox(width: 8),
            Text(t.$2, style: TextStyle(color: _C.navyMid, fontSize: 12)),
          ]),
        )),
      ]),
    );
  }
}