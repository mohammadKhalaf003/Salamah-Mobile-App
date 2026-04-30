import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import '../../core/api_service.dart';
import '../auth/login_page.dart';
import 'dart:math' as math;
import 'dart:convert';
import 'dart:async';
import 'patient_report_page.dart';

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
  static const amber       = Color(0xFFB7791F);
  static const amberBg     = Color(0xFFFFF8E6);
  static const red         = Color(0xFFE53E3E);
  static const redBg       = Color(0xFFFFF5F5);
  static const redBorder   = Color(0xFFFEB2B2);
  static const pink     = Color(0xFFFF4FA3);
  static const pinkBg   = Color(0xFFFFE6F2);
  static const pinkBorder = Color(0xFFFFB3D3);
  }

List<dynamic> _myLogs = [];

// ─────────────────────────────────────────────
// Background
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
          col.withOpacity( op), col.withOpacity( 0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
    blob(Offset(w*.88+math.sin(t*math.pi*2)*18, h*.08+math.cos(t*math.pi*2)*12), w*.5, const Color(0xFFFFD4B8), .60);
    blob(Offset(w*.08+math.cos(t*math.pi*2+1.3)*14, h*.82+math.sin(t*math.pi*2+1.3)*16), w*.55, const Color(0xFFB8D8FF), .55);
    blob(Offset(w*.15+math.sin(t*math.pi*2+2.1)*10, h*.38+math.cos(t*math.pi*2+2.1)*12), w*.28, const Color(0xFFD4CCFF), .38);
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
    builder: (_, __) => CustomPaint(
      painter: _BgPainter(_ctrl.value),
      child: Container(decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFFEEF5FF), Color(0xFFF5F9FF), Color(0xFFEDF4FF), Color(0xFFF8F6FF)],
          stops: [0, .35, .70, 1],
        ),
      )),
    ),
  );
}

// ─────────────────────────────────────────────
// Scan flash enum
// ─────────────────────────────────────────────
enum ScanFlash { none, success, warning, error, allergy, disease  }

// ─────────────────────────────────────────────
// Patient model — يتعبأ من الـ API
// ─────────────────────────────────────────────
class Patient {
  final String name, nationalId, birthdate, gender, nationality, mobile, email, address;
  final String bloodType, allergies, chronicDiseases, malignantHistory, medications, notes, emergencyContact, type;
  final double accuracy;
  final String? imageUrl;

  const Patient({
    required this.name, required this.nationalId, required this.birthdate, required this.gender,
    required this.nationality, required this.mobile, required this.email, required this.address,
    required this.bloodType, required this.allergies, required this.chronicDiseases,
    required this.malignantHistory, required this.medications, required this.notes,
    required this.emergencyContact, required this.type, required this.accuracy, this.imageUrl,
  });

  factory Patient.fromApi(Map<String, dynamic> data, double acc) {
    return Patient(
      name: data['name'] ?? 'Unknown',
      nationalId: data['national_id'] ?? '',
      birthdate: data['birthdate'] ?? '',
      gender: data['gender'] ?? '',
      nationality: data['nationality'] ?? '',
      mobile: data['mobile'] ?? '',
      email: data['email'] ?? '',
      address: data['address'] ?? '',
      bloodType: data['blood_type'] ?? 'Unknown',
      allergies: data['allergies'] ?? 'None',
      chronicDiseases: data['chronic_diseases'] ?? 'None',
      malignantHistory: data['malignant_history'] ?? 'None',
      medications: data['medications'] ?? 'None',
      notes: data['notes'] ?? '',
      emergencyContact: data['emergency_contact'] ?? '', // التأكد من الاسم هنا
      type: data['type'] ?? 'adult',
      accuracy: acc,
      imageUrl: data['image_url'],
    );
  }
}


// ─────────────────────────────────────────────
// Oval scanner painter
// ─────────────────────────────────────────────
class _OvalScannerPainter extends CustomPainter {
  final double pulse;
  final Color borderColor;
  _OvalScannerPainter({required this.pulse, required this.borderColor});
  
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * .47;
    final rw = size.width * .42;
    final rh = size.height * .44;
    final ovalRect = Rect.fromCenter(center: Offset(cx, cy), width: rw*2, height: rh*2);

    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addOval(ovalRect)
        ..fillType = PathFillType.evenOdd,
      Paint()..color = const Color(0xFFEEF5FF).withOpacity( .72),
    );

    canvas.drawOval(ovalRect, Paint()
      ..color = borderColor.withOpacity( .85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 + pulse * 1.2);

    canvas.drawOval(ovalRect, Paint()
      ..color = borderColor.withOpacity( .15 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 + pulse * 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));

    final bPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2 - math.pi / 4;
      final ax = cx + rw * math.cos(angle);
      final ay = cy + rh * math.sin(angle) * (rh / rw);
      canvas.drawArc(Rect.fromCenter(center: Offset(ax, ay), width: 26, height: 26),
          angle - .3, .6, false, bPaint);
    }

    final lineY = cy - rh + rh * 2 * ((pulse + 1) / 2);
    if (lineY > cy - rh && lineY < cy + rh) {
      canvas.drawLine(Offset(cx-rw+14, lineY), Offset(cx+rw-14, lineY),
          Paint()..color = borderColor.withOpacity( .55)..strokeWidth = 1.5);
    }
  }

  @override
  bool shouldRepaint(_OvalScannerPainter old) => old.pulse != pulse || old.borderColor != borderColor;
}

// ─────────────────────────────────────────────
// Camera widget
// ─────────────────────────────────────────────
class _CameraWidget extends StatelessWidget {
  final CameraController controller;
  const _CameraWidget({required this.controller});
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
// Paramedic Home Page
// ─────────────────────────────────────────────
class ParamedicHomePage extends StatefulWidget {
  final String paramedicName;
  const ParamedicHomePage({super.key, this.paramedicName = ' Doctor'});
  @override
  State<ParamedicHomePage> createState() => _ParamedicHomePageState();
}

class _ParamedicHomePageState extends State<ParamedicHomePage>
    with TickerProviderStateMixin {

  late final AnimationController _bgCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _flashCtrl;
  late final AnimationController _enterCtrl;
  final _searchCtrl  = TextEditingController();
  final _searchFocus = FocusNode(); 

  String    _statusText   = 'Initializing AI Camera...';
  Color     _statusColor  = _C.accent;
  bool      _isProcessing = false;
  ScanFlash _flash        = ScanFlash.none;

  CameraController? _camCtrl;
  bool _camReady   = false;
  bool _usingFront = true;

  // ── Timer للسكان التلقائي كل 3 ثواني ─────────
  Timer? _scanTimer;
  String ? paramedicName ;
  bool _isSwitching = false;
  Future<void> _switchCamera() async {
  if (_isProcessing || _isSwitching || !_camReady) return;
  
  _isSwitching = true;
  _scanTimer?.cancel(); // إيقاف التايمر فوراً

  setState(() {
    _camReady = false;
    _statusText = 'Switching camera...';
    _statusColor = _C.amber;
  });

  try {
    // 1. أهم خطوة: إغلاق الكاميرا الحالية تماماً قبل عمل أي شيء
    await _camCtrl?.dispose();
    _camCtrl = null; 

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    // 2. اختيار الكاميرا المعاكسة
    final targetDirection = _usingFront 
        ? CameraLensDirection.back 
        : CameraLensDirection.front;

    final target = cameras.firstWhere(
      (c) => c.lensDirection == targetDirection,
      orElse: () => cameras.first,
    );

    // 3. إنشاء الكنترولر الجديد
    final newCtrl = CameraController(
      target,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    // 4. التشغيل
    await newCtrl.initialize();

    if (!mounted) {
      await newCtrl.dispose();
      return;
    }

    setState(() {
      _camCtrl = newCtrl;
      _camReady = true;
      _usingFront = !_usingFront;
      _statusText = 'System Active: Scanning...';
      _statusColor = _C.green;
    });

    // 5. إعادة تشغيل التايمر بعد استقرار الكاميرا
    _startAutoScan();
    
  } catch (e) {
    debugPrint("Camera Switch Error: $e");
    if (mounted) {
      setState(() {
        _statusText = 'Camera switch failed';
        _statusColor = _C.red;
      });
    }
  } finally {
    _isSwitching = false;
  }
}
  
  Future<void> _loadParamedicName() async {
    try {
      final response = await ApiService.instance.get('/paramedic/profile');
      setState(() {
        paramedicName = response['fullname'] ;
      });
    } catch (e) {
      paramedicName = 'Paramedic';
    }
  }
  final List<Patient> _recentScans = [];

  @override
  void initState() {
    super.initState();
    _loadParamedicName();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    
    ));
    _bgCtrl    = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _flashCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

    _initCamera(front: true);
    fetchMyLogs();
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _camCtrl?.dispose();
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    _flashCtrl.dispose();
    _enterCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  // ── Camera init ───────────────────────────────
  Future<void> _initCamera({bool front = true}) async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() { _statusText = 'No camera found'; _statusColor = _C.red; });
        return;
      }
      final cam = cameras.firstWhere(
        (c) => c.lensDirection == (front ? CameraLensDirection.front : CameraLensDirection.back),
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(cam, ResolutionPreset.medium,
          enableAudio: false, imageFormatGroup: ImageFormatGroup.jpeg);
      await ctrl.initialize();
      if (!mounted) return;
      await _camCtrl?.dispose();
      setState(() {
        _camCtrl    = ctrl;
        _camReady   = true;
        _usingFront = front;
        _statusText  = 'System Active: Scanning...';
        _statusColor = _C.green;
      });
      // ابدأ السكان التلقائي بعد ما الكاميرا تجهز
      _startAutoScan();
    } catch (e) {
      setState(() { _statusText = 'Camera access denied'; _statusColor = _C.red; });
    }
  }

  // ── Auto scan كل 3 ثواني ──────────────────────
  void _startAutoScan() {
    _scanTimer?.cancel();
    _scanTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_isProcessing && _camReady) _captureAndScan();
    });
  }

  // ── التقاط الصورة وإرسالها للـ API ───────────
  Future<void> _captureAndScan() async {
    if (_camCtrl == null ||
    !_camCtrl!.value.isInitialized ||
    _camCtrl!.value.isTakingPicture || // 🔥 هذا السطر الجديد
    _isProcessing) return;
    setState(() {
      _isProcessing = true;
      _statusText   = 'Scanning...';
      _statusColor  = _C.accent;
    });

    try {
      // 1. التقاط الصورة
      final XFile imageFile = await _camCtrl!.takePicture();
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // 2. إرسال للـ API
      final response = await ApiService.instance.postAuth(
        '/paramedic/scan',
        {'image_base64': base64Image},
      );

      if (!mounted) return;

      final status = response['status'];

      if (status == 'found') {
        final accuracy = (response['accuracy'] as num).toDouble();
        final patient  = Patient.fromApi(response['patient'], accuracy);
        final hasAllergy = patient.allergies.toLowerCase() != 'none';
        final hasDisease = patient.chronicDiseases.trim().toLowerCase() != 'none';
        final isHighMatch = accuracy > 80;

        setState(() {
          _flash       = hasAllergy ? ScanFlash.allergy : ScanFlash.success;
          _statusText  = hasAllergy
              ? '⚠️ ALLERGY · ${patient.name} (${accuracy.toStringAsFixed(1)}%)'
              : '✅ Match: ${patient.name} (${accuracy.toStringAsFixed(1)}%)';
          _statusColor = hasAllergy ? _C.red : _C.green;
          _isProcessing = false;
          if (!_recentScans.any((p) => p.nationalId == patient.nationalId)) {
            _recentScans.insert(0, patient);
          }
        });
        fetchMyLogs();

        _flashCtrl.forward().then((_) { if (mounted) _flashCtrl.reverse(); });

        // اعرض بيانات المريض تلقائياً
        _showPatientSheet(patient);

        // بعد 4 ثواني ارجع لوضع السكان
        await Future.delayed(const Duration(seconds: 4));
        if (mounted) {
          setState(() {
            _flash       = ScanFlash.none;
            _statusText  = 'System Active: Scanning...';
            _statusColor = _C.green;
          });
        }

      } else if (status == 'unknown') {
        setState(() {
          _flash       = ScanFlash.error;
          _statusText  = '❌ Identity Not Found';
          _statusColor = _C.red;
          _isProcessing = false;
        });
        _flashCtrl.forward().then((_) { if (mounted) _flashCtrl.reverse(); });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) setState(() { _flash = ScanFlash.none; _statusText = 'System Active: Scanning...'; _statusColor = _C.green; });

      } else if (status == 'no_face') {
        // لا يوجد وجه — ما نعرض إشعار بس نواصل
        setState(() { _isProcessing = false; _statusText = 'System Active: Scanning...'; _statusColor = _C.green; });

      } else {
        setState(() { _isProcessing = false; _statusText = 'System Active: Scanning...'; _statusColor = _C.green; });
      }

    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusText   = 'Connection error. Retrying...';
          _statusColor  = _C.amber;
        });
      }
    }
  }
  Future<void> _onSearch() async {
  final query = _searchCtrl.text.trim();
  if (query.isEmpty) return;

  FocusScope.of(context).unfocus();

  setState(() {
    _isProcessing = true;
    _statusText   = 'Searching...';
    _statusColor  = _C.accent;
  });

  try {
    final response = await ApiService.instance.postAuth(
      '/paramedic/search',
      {
        'query': query, 
      },
    );
    print("PATIENT 👉 ${response['patient']}");

    if (!mounted) return;

    final status = response['status'];

    if (status == 'found') {
      final accuracy = (response['accuracy'] as num?)?.toDouble() ?? 100.0;
      final patient  = Patient.fromApi(response['patient'], accuracy);
      final hasAllergy = patient.allergies.toLowerCase() != 'none';

      setState(() {
        _flash = patient.allergies.toLowerCase() != 'none' ? ScanFlash.allergy : ScanFlash.success;      
          
          _myLogs.insert(0, {
        'name': patient.name,
        'national_id': patient.nationalId,
        'blood_type': patient.bloodType,
        'allergies': patient.allergies,
        'image_url': patient.imageUrl,
        'emergency_contact': patient.emergencyContact,
        // أضف أي حقول أخرى تحتاجها الـ Card
      });
          _isProcessing = false;
        });
        
        fetchMyLogs();
        _showPatientSheet(patient);
    } else {
      setState(() {
        _flash       = ScanFlash.error;
        _statusText  = '❌ Not Found';
        _statusColor = _C.red;
        _isProcessing = false;
      });

      _flashCtrl.forward().then((_) {
        if (mounted) _flashCtrl.reverse();
      });
    }

  } catch (e) {
    setState(() {
      _isProcessing = false;
      _statusText   = 'Connection error';
      _statusColor  = _C.amber;
    });
  }

  _searchCtrl.clear();
}
Future<void> fetchMyLogs() async {
  try {
    final data = await ApiService.instance.get('/paramedic/my-logs');
    
    print("LOGS 👉 $data"); 
    
    setState(() {
      _myLogs = data['logs'] ?? [];
    });
  } catch (e) {
    print("ERROR: $e");
  }
}
  
  
    Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Row(children: [
        Expanded(
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _C.fieldBorder),
            ),
            child: Row(children: [
              const SizedBox(width: 12),
              Icon(Icons.fingerprint_rounded, size: 18, color: _C.steel),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onSubmitted: (_) => _onSearch(),
                  decoration: const InputDecoration(
                    hintText: 'Search by National ID...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _onSearch,
          child: Container(
            height: 46,
            width: 52,
            decoration: BoxDecoration(
              color: _C.accent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ),
      ]),
    );
  }
  Color get _flashColor => switch (_flash) {
    ScanFlash.success => _C.green,
    ScanFlash.warning => _C.amber,
    ScanFlash.error   => _C.red,
    ScanFlash.allergy => _C.red,
    ScanFlash.disease => _C.pink,
    ScanFlash.none    => Colors.transparent,
  };

  Color get _ovalColor {
    if (_isProcessing)           return _C.accent;
    if (_statusColor == _C.green) return _C.green;
    if (_statusColor == _C.red)   return _C.red;
    if (_statusColor == _C.amber) return _C.amber;
    return _C.accent;
  }


 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),

        // Flash overlay
        AnimatedBuilder(
          animation: _flashCtrl,
          builder: (context, child) {
            if (_flash == ScanFlash.none) return const SizedBox.shrink();
            return Positioned.fill(child: IgnorePointer(child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: _flashColor.withOpacity( .65 * _flashCtrl.value), width: 10),
                color: _flashColor.withOpacity( .06 * _flashCtrl.value),
              ),
            )));
          },
        ),

        // Allergy pulsing border
        if (_flash == ScanFlash.allergy)
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, child) => Positioned.fill(child: IgnorePointer(child: Container(
              decoration: BoxDecoration(border: Border.all(
                color: _C.red.withOpacity( .30 + .35 * _pulseCtrl.value),
                width: 6 + 4 * _pulseCtrl.value,
              )),
            ))),
          ),

        SafeArea(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _enterCtrl, curve: const Interval(0, .6, curve: Curves.easeOut)),
            child: Column(children: [
              _buildNav(),
              _buildSearchBar(),
              Expanded(child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(children: [
                  const SizedBox(height: 12),
                  _buildScanner(),
                  _buildStatusBar(),
                  _buildInfoText(),
                  _buildSwitchBtn(),
                  
                  if (_myLogs.isNotEmpty) _buildRecentLogs(),
                  const SizedBox(height: 30),
                ]),
              )),
            ]),
          ),
        ),
      ]),
    );
  }

  // ─── Nav ──────────────────────────────────────
  Widget _buildNav() {
    return Container(
      height: 60,
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity( .08), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(color: _C.accent, borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: _C.accent.withOpacity( .30), blurRadius: 10, offset: const Offset(0, 3))]),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('SALAMEH', style: TextStyle(color: _C.navy, fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 2.5)),
          Text('Emergency Response', style: TextStyle(color: _C.steel, fontSize: 10)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: _C.fieldBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.fieldBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 7, height: 7, decoration: const BoxDecoration(color: _C.green, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(
              paramedicName ?? '',
              style: TextStyle(
                color: _C.navyMid,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ]),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
          child: Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: _C.fieldBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.fieldBorder)),
            alignment: Alignment.center,
            child: Icon(Icons.logout_rounded, size: 17, color: _C.steel),
          ),
        ),
      ]),
    );
  }

 
 // ─── Scanner ──────────────────────────────────
  Widget _buildScanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _C.fieldBorder, width: 1.2),
            boxShadow: [BoxShadow(
              color: const Color(0xFF3A6EA5).withOpacity( .12),
              blurRadius: 28,
              offset: const Offset(0, 10),
            )],
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(children: [

            if (_camReady && _camCtrl != null)
              Positioned.fill(
                child: _CameraWidget(controller: _camCtrl!),
              )
            else
              Positioned.fill(
                child: Center(child: Text('Starting camera...')),
              ),

            Positioned.fill(
              child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (context, child) => CustomPaint(
                  painter: _OvalScannerPainter(
                    pulse: _pulseCtrl.value,
                    borderColor: _ovalColor,
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
 // ─── Status bar ───────────────────────────────
  Widget _buildStatusBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _statusColor.withOpacity( .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _statusColor.withOpacity( .25)),
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: _statusColor, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(_statusText, style: TextStyle(color: _statusColor, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  // ─── Info text ────────────────────────────────
  Widget _buildInfoText() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Text(
        'Position the patient\'s face within the oval. Scanning automatically every 3 seconds.',
        textAlign: TextAlign.center,
        style: TextStyle(color: _C.steel, fontSize: 11.5, height: 1.5),
      ),
    );
  }

  // ─── Switch camera button ─────────────────────
  Widget _buildSwitchBtn() {
    return GestureDetector(
      onTap: () async {
        await _switchCamera();
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity( .9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _C.fieldBorder),
        ),
        alignment: Alignment.center,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.flip_camera_ios_rounded, size: 17, color: _C.navyMid),
          const SizedBox(width: 8),
          Text(_usingFront ? 'Switch to Back Camera' : 'Switch to Front Camera',
              style: TextStyle(color: _C.navyMid, fontWeight: FontWeight.w600, fontSize: 13)),
        ]),
      ),
    );
  }

  // ─── Recent scans ─────────────────────────────
 Widget _buildRecentLogs() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
        child: Text(
          'Recent Identifications',
          style: TextStyle(
            color: _C.navy,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),

      ..._myLogs.map((log) => _recentLogCard(log)),
    ],
  );
}

Widget _recentLogCard(dynamic log) {
  final hasAllergy =
      (log['allergies'] ?? 'none').toString().toLowerCase() != 'none';

  return GestureDetector(
    onTap: () {
      Navigator.push(context, MaterialPageRoute(builder: (_) => PatientReportPage(
    patient: PatientData(
      name: log['name'] ?? 'Unknown',
      nationalId: log['national_id'] ?? '',
      bloodType: log['blood_type'] ?? 'Unknown',
      allergies: log['allergies'] ?? 'None',
      chronicDiseases: log['chronic_diseases'] ?? 'None',
      malignantHistory: log['malignant_history'] ?? 'None',
      emergencyContact: log['emergency_contact'] ?? 'N/A',
      notes: log['notes'] ?? '',
      imageUrl: log['image_url'],
      birthdate: log['birthdate'],
      gender: log['gender'],
      address: log['address'],
      mobile: log['mobile'],
      email: log['email'],
      accuracy: 'Recent Scan',
    ),
    doctorName: paramedicName ?? widget.paramedicName,
         ),
        ),
      );
    },
    child: Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasAllergy ? _C.redBorder : _C.fieldBorder,
          width: hasAllergy ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A6EA5).withOpacity( .06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          // 🖼️ الصورة أو الحرف
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: hasAllergy ? _C.redBg : _C.fieldBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: hasAllergy ? _C.red : _C.fieldBorder,
                width: 1.5,
              ),
            ),
            child: ClipOval(
              child: log['image_url'] != null && log['image_url'] != ""
                  ? Image.network(log['image_url'], fit: BoxFit.cover)
                  : Center(
                      child: Text(
                        log['name'][0],
                        style: TextStyle(
                          color: hasAllergy ? _C.red : _C.navy,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
            ),
          ),

          const SizedBox(width: 12),

          // 👤 الاسم + الحالة
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log['name'] ?? '',
                  style: TextStyle(
                    color: _C.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),

                if (hasAllergy)
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          size: 11, color: _C.red),
                      const SizedBox(width: 4),
                      Text(
                        'ALLERGY: ${log['allergies']}',
                        style: TextStyle(
                          color: _C.red,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Recent',
                    style: TextStyle(
                      color: _C.steel,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),

          // 🩸 Blood type
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: hasAllergy ? _C.redBg : _C.fieldBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasAllergy ? _C.redBorder : _C.fieldBorder,
              ),
            ),
            child: Text(
              log['blood_type'] ?? '',
              style: TextStyle(
                color: hasAllergy ? _C.red : _C.navyMid,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const SizedBox(width: 6),

          Icon(Icons.chevron_right_rounded,
              size: 17, color: _C.steel),
        ],
      ),
    ),
  );
}
  // ─── Patient bottom sheet ─────────────────────
  void _showPatientSheet(Patient p) {
    _scanTimer?.cancel();
    final hasAllergy = p.allergies.toLowerCase() != 'none';
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9FF),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: hasAllergy ? _C.redBorder : _C.fieldBorder),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(color: _C.fieldBorder, borderRadius: BorderRadius.circular(2))),
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: hasAllergy ? _C.redBg : _C.fieldBg, shape: BoxShape.circle,
              border: Border.all(color: hasAllergy ? _C.red : _C.fieldBorder, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(p.name[0], style: TextStyle(color: hasAllergy ? _C.red : _C.navy, fontWeight: FontWeight.w900, fontSize: 24)),
          ),
          const SizedBox(height: 12),
          Text(p.name, style: TextStyle(color: _C.navy, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('ID: ${p.nationalId}', style: TextStyle(color: _C.steel, fontSize: 13)),
          if (p.accuracy > 0) ...[
            const SizedBox(height: 4),
            Text('Match: ${p.accuracy.toStringAsFixed(1)}%',
                style: TextStyle(color: _C.green, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _infoChip('Blood Type', p.bloodType, Icons.bloodtype_outlined, _C.red, _C.redBg, _C.redBorder)),
            const SizedBox(width: 12),
            Expanded(child: _infoChip(
              hasAllergy ? '⚠️ ALLERGY' : 'Allergies', p.allergies,
              Icons.warning_amber_rounded,
              hasAllergy ? _C.red : _C.steel,
              hasAllergy ? _C.redBg : _C.fieldBg,
              hasAllergy ? _C.redBorder : _C.fieldBorder,
            )),
          ]),
          if (p.chronicDiseases.isNotEmpty && p.chronicDiseases != 'None') ...[
            const SizedBox(height: 10),
            _infoChipFull('Chronic Diseases', p.chronicDiseases, Icons.monitor_heart_outlined, _C.amber, _C.amberBg),
          ],
          if (p.medications.isNotEmpty && p.medications != 'None') ...[
            const SizedBox(height: 10),
            _infoChipFull('Medications', p.medications, Icons.medication_outlined, _C.navyMid, _C.fieldBg),
          ],
          if (p.emergencyContact.isNotEmpty && p.emergencyContact != 'N/A') ...[
            const SizedBox(height: 10),
            _infoChipFull('Emergency Contact', p.emergencyContact, Icons.phone_outlined, _C.green, _C.greenBg),
          ],
          const SizedBox(height: 20),
          // زر "Full Report"
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              Navigator.push(context, MaterialPageRoute(builder: (_) => PatientReportPage(
                patient: PatientData(
                name: p.name,
                nationalId: p.nationalId,
                birthdate: p.birthdate,
                gender: p.gender,
                nationality: p.nationality,
                mobile: p.mobile,
                email: p.email,
                address: p.address,
                bloodType: p.bloodType,
                allergies: p.allergies,
                chronicDiseases: p.chronicDiseases,
                malignantHistory: p.malignantHistory,
                emergencyContact: p.emergencyContact,
                notes: p.notes,
                imageUrl: p.imageUrl,
                accuracy: '${p.accuracy.toStringAsFixed(1)}%',
              ),
              doctorName: paramedicName ?? widget.paramedicName,
            ))).then((_) {
              _startAutoScan();
            });
            },
            child: Container(
              width: double.infinity, height: 52,
              decoration: BoxDecoration(
                color: _C.accent, borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: _C.accent.withOpacity( .38), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              alignment: Alignment.center,
              child: const Text('View Full Report', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.pop(ctx),
            child: Container(
              width: double.infinity, height: 46,
              decoration: BoxDecoration(color: _C.fieldBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: _C.fieldBorder)),
              alignment: Alignment.center,
              child: Text('Close', style: TextStyle(color: _C.navyMid, fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ),
          const SizedBox(height: 4),
        ]),
      ),
    );
  }

  Widget _infoChip(String label, String value, IconData icon, Color color, Color bg, Color border) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: .8)),
        ]),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: _C.navy, fontSize: 15, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _infoChipFull(String label, String value, IconData icon, Color color, Color bg) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: color.withOpacity( .25))),
      child: Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: .8)),
          const SizedBox(height: 3),
          Text(value, style: TextStyle(color: _C.navy, fontSize: 13, fontWeight: FontWeight.w600)),
        ])),
      ]),
    );
  }
  Widget _patientAvatar(Patient p) {
  final url = p.imageUrl;
  return Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: _C.fieldBg,
      shape: BoxShape.circle,
      border: Border.all(color: _C.fieldBorder),
    ),
    child: ClipOval(
      child: (url != null && url.isNotEmpty)
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: Text(
                  p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
                  style: TextStyle(
                    color: _C.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            )
          : Center(
              child: Text(
                p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
                style: TextStyle(
                  color: _C.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
    ),
  );
}
}