import 'package:flutter/material.dart';
import 'package:frontend/features/user/profile/face_id_page.dart';
import '../../core/auth_provider.dart';
import '../user/terms_page.dart';
import '../../shared/app_language.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';


// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy       = Color(0xFF1A3A5C);
  static const navyMid    = Color(0xFF2D5480);
  static const steel      = Color(0xFF4A7BA8);
  static const accent     = Color(0xFFFF6A2B);
  //static const accentLight= Color(0xFFFFF0E8);
  static const fieldBg    = Color(0xFFF0F6FF);
  static const fieldBorder= Color(0xFFCCDEF5);
  static const focusBorder= Color(0xFF4A90D9);
  //static const stepDone   = Color(0xFFFF6A2B);
  static const stepIdle   = Color(0xFFDDE7FF);
  //static const bgStart    = Color(0xFFEEF5FF);
  //static const bgEnd      = Color(0xFFF8F6FF);
}

// ─────────────────────────────────────────────
// Background painter (same light airy blobs)
// ─────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width; final h = size.height;

    void blob(Offset c, double r, Color col, double op) {
      canvas.drawCircle(c, r,
        Paint()..shader = RadialGradient(colors: [
          col.withOpacity(op), col.withOpacity(0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }

    blob(Offset(w * .85 + math.sin(t * math.pi * 2) * 18,
                h * .10 + math.cos(t * math.pi * 2) * 12),
        w * .55, const Color(0xFFFFD4B8), .68);

    blob(Offset(w * .10 + math.cos(t * math.pi * 2 + 1.3) * 14,
                h * .80 + math.sin(t * math.pi * 2 + 1.3) * 18),
        w * .60, const Color(0xFFB8D8FF), .62);

    blob(Offset(w * .18 + math.sin(t * math.pi * 2 + 2.1) * 10,
                h * .32 + math.cos(t * math.pi * 2 + 2.1) * 14),
        w * .32, const Color(0xFFD4CCFF), .42);

    blob(Offset(w * .88 + math.cos(t * math.pi * 2 + 3.5) * 12,
                h * .68 + math.sin(t * math.pi * 2 + 3.5) * 16),
        w * .26, const Color(0xFFB8EDD8), .38);

    final dots = [
      Offset(w * .06, h * .18), Offset(w * .94, h * .27),
      Offset(w * .12, h * .58), Offset(w * .90, h * .52),
      Offset(w * .48, h * .05), Offset(w * .74, h * .88),
    ];
    for (int i = 0; i < dots.length; i++) {
      final p = .5 + .5 * math.sin(t * math.pi * 2 + i * 1.1);
      canvas.drawCircle(dots[i], 2 + p * 1.2,
        Paint()..color = const Color(0xFF3A6EA5).withOpacity(.10 + p * .08));
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
// Register Page
// ─────────────────────────────────────────────
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with TickerProviderStateMixin {

  // ── Animation controllers ──
  late final AnimationController _bgCtrl;
  late final AnimationController _enterCtrl;
  late final AnimationController _stepCtrl;   // step-change slide
  late final AnimationController _logoCtrl;
  late final AnimationController _btnCtrl;

  late final Animation<double> _logoBounce;
  late final Animation<double> _btnScale;
  late final Animation<double> _stepFade;
  late final Animation<Offset>  _stepSlide;

  // ── Step state ──
  int _step = 0; // 0-based: 0=Info 1=Phone OTP 2=Login 3=Email OTP
  bool _slideForward = true;

  // ── Form controllers ──
  final _firstCtrl   = TextEditingController();
  final _lastCtrl    = TextEditingController();
  final _mobileCtrl  = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confCtrl    = TextEditingController();
  final _idCtrl = TextEditingController();
  final _idFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool  _obscurePass = true;
  bool  _obscureConf = true;
  bool  _termsChecked = false;
  DateTime? _birthdate;

  // OTP boxes (6 digits × 2 steps)
  final List<TextEditingController> _phoneOtp =
      List.generate(6, (_) => TextEditingController());
  final List<TextEditingController> _emailOtp =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _phoneOtpFocus =
      List.generate(6, (_) => FocusNode());
  final List<FocusNode> _emailOtpFocus =
      List.generate(6, (_) => FocusNode());

  // Focus nodes for form fields
  final _firstFocus  = FocusNode();
  final _lastFocus   = FocusNode();
  final _mobileFocus = FocusNode();
  final _emailFocus  = FocusNode();
  final _passFocus   = FocusNode();
  final _confFocus   = FocusNode();


  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 8))..repeat();

    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900));

    _stepCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 380));

    _logoCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 850));
    _logoBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));

    _btnCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 110),
        reverseDuration: const Duration(milliseconds: 200));
    _btnScale = Tween<double>(begin: 1.0, end: 0.96).animate(
        CurvedAnimation(parent: _btnCtrl, curve: Curves.easeIn));

    _stepFade = CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut);
    _stepSlide = Tween<Offset>(
      begin: const Offset(0.12, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOutCubic));

    _logoCtrl.forward();
    Future.delayed(const Duration(milliseconds: 60), () {
      _enterCtrl.forward();
      _stepCtrl.forward();
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _enterCtrl.dispose(); _idCtrl.dispose(); _idFocus.dispose();
    _stepCtrl.dispose(); _logoCtrl.dispose(); _btnCtrl.dispose();
    _firstCtrl.dispose(); _lastCtrl.dispose(); _mobileCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confCtrl.dispose();
    for (final c in [..._phoneOtp, ..._emailOtp]) { c.dispose(); }
    for (final f in [..._phoneOtpFocus, ..._emailOtpFocus,
                     _firstFocus, _lastFocus, _mobileFocus,
                     _emailFocus, _passFocus, _confFocus]) { f.dispose(); }
    super.dispose();
  }

  void _showError(String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
}

  void _goTo(int target) {
    setState(() {
      _slideForward = target > _step;
      _step = target;
      _stepSlide = Tween<Offset>(
        begin: Offset(_slideForward ? 0.12 : -0.12, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
          parent: _stepCtrl, curve: Curves.easeOutCubic));
    });
    _stepCtrl
      ..reset()
      ..forward();
  }

  void _showSecurityChoiceSheet(BuildContext context, String email, String pass) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("تأمين الحساب", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.face_outlined, color: Color(0xFFFF6A2B)),
            title: const Text("تفعيل بصمة الوجه"),
            onTap: () async {
              await context.read<AuthProvider>().enableBiometrics(email, pass);
              Navigator.pop(ctx);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FaceIdPage(userName: email)));
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.grid_view_rounded, color: Color(0xFF1A3A5C)),
            title: const Text("تفعيل الرمز السري (PIN)"),
            onTap: () {
              Navigator.pop(ctx);
              _showSetupPinDialog(context, email, pass);
            },
          ),
        ],
      ),
    ),
  );
}

  void _showEnableBiometricSheet(BuildContext context, String email, String pass) {
  showModalBottomSheet(
    context: context,
    isDismissible: false,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.face_unlock_rounded, size: 60, color: Color(0xFFFF6A2B)),
          const SizedBox(height: 16),
          const Text("تفعيل تسجيل الدخول السريع", 
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 10),
          const Text("هل تريد تفعيل بصمة الوجه لفتح التطبيق بسهولة في المرات القادمة؟", 
            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          
          // زر "نعم": بحفظ البيانات وبوديه على صفحة تسجيل الوجه بالسيرفر
          GestureDetector(
            onTap: () async {
              await context.read<AuthProvider>().enableBiometrics(email, pass);
              Navigator.pop(ctx); // سكر الشيت
              // وديه يسجل وجهه بالسيرفر (FaceIdPage)
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FaceIdPage(userName: email)));
            },
            child: Container(
              width: double.infinity, height: 52,
              decoration: BoxDecoration(color: const Color(0xFFFF6A2B), borderRadius: BorderRadius.circular(16)),
              alignment: Alignment.center,
              child: const Text("نعم، تفعيل الآن", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // زر "ليس الآن": بسكر الشيت وبسكر صفحة التسجيل (برجع للـ Login)
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);      // سكر الشيت
              Navigator.pop(context);  // سكر صفحة التسجيل (ارجع للـ Login)
            },
            child: const Text("ليس الآن، العودة لتسجيل الدخول", style: TextStyle(color: Color(0xFF4A7BA8))),
          ),
        ],
      ),
    ),
  );
}

 Future<void> _onNext() async {
  _btnCtrl.forward().then((_) => _btnCtrl.reverse());
  final auth = Provider.of<AuthProvider>(context, listen: false);

  if (_step == 0) {
    if (_firstCtrl.text.isEmpty ||
        _lastCtrl.text.isEmpty ||
        _idCtrl.text.isEmpty ||
        _birthdate == null) {
      _showError(context.s.fillAllField);
      return;
    }

    if (_idCtrl.text.length < 8) {
      _showError("The national number must be at least 8 digits");
      return;
    }

    final phone = _mobileCtrl.text.trim();

    if (phone.isEmpty) {
      _showError("Please enter your phone number");
      return;
    } else if (phone.length < 9) {
      _showError("Phone number must be at least 9 digits");
      return;
    }

    final bool? confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: _C.fieldBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _C.accent.withOpacity(.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: _C.accent,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Confirm ID",
              style: TextStyle(
                color: _C.navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "الرجاء التأكد من الرقم الوطني أو رقم جواز السفر، لأنه لا يمكن تعديله لاحقاً.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _C.steel,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(ctx, false),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _C.fieldBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _C.fieldBorder),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        "Edit",
                        style: TextStyle(
                          color: _C.navyMid,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(ctx, true),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: _C.accent,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: _C.accent.withOpacity(.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        "Confirm",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      _goTo(1);
    }
    return;
  }

  if (_step == 1) {
    _goTo(2);
    return;
  }

  if (_step == 2) {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty || !_termsChecked) {
      _showError(context.s.fillAllField);
      return;
    }

    if (_passCtrl.text != _confCtrl.text) {
      _showError("كلمة المرور غير متطابقة");
      return;
    }

    final userData = {
      "fullname": "${_firstCtrl.text.trim()} ${_lastCtrl.text.trim()}",
      "email": _emailCtrl.text.trim().toLowerCase(),
      "nationalityid": _idCtrl.text.trim(),
      "mobile": _mobileCtrl.text.trim(),
      "birthdate": _birthdate!.toIso8601String().split('T')[0],
      "password": _passCtrl.text,
    };

    final error = await auth.initiateRegister(userData);
    if (error == null) {
      _goTo(3);
    } else {
      _showError(error);
    }
    return;
  }

  if (_step == 3) {
    final otp = _emailOtp.map((c) => c.text).join();
    final error = await auth.verifyRegister(_emailCtrl.text.trim(), otp);

    if (error == null) {
      await auth.login(email: _emailCtrl.text.trim(), password: _passCtrl.text);
      _showSecurityChoiceSheet(context, _emailCtrl.text, _passCtrl.text);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("تم تفعيل الحساب بنجاح!")),
      );
    } else {
      _showError(error);
    }
  }
}
  void _onBack() => _goTo(_step - 1);

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFEEF5FF), Color(0xFFF5F9FF),
                  Color(0xFFEDF4FF), Color(0xFFF8F6FF),
                ],
                stops: [0, .35, .70, 1],
              ),
            ),
          ),
          CustomPaint(painter: _BgPainter(_bgCtrl.value),
              size: Size.infinite),
          SafeArea(child: _buildContent()),
        ]),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 52),
            _buildHeader(),
            const SizedBox(height: 32),
            _buildStepper(),
            const SizedBox(height: 28),
            _buildStepContent(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─── Header (logo + title) ────────────────────
  Widget _buildHeader() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(0, .5, curve: Curves.easeOut)),
      child: SlideTransition(
        position: Tween<Offset>(
            begin: const Offset(0, .2), end: Offset.zero).animate(
          CurvedAnimation(parent: _enterCtrl,
              curve: const Interval(0, .5, curve: Curves.easeOutCubic))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _C.fieldBorder, width: 1.1),
                ),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: _C.navyMid),
              ),
            ),
            const SizedBox(width: 12),
            ScaleTransition(
              scale: _logoBounce,
              child: Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: _C.accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(
                    color: _C.accent.withOpacity(.38),
                    blurRadius: 20, offset: const Offset(0, 8))],
                ),
                alignment: Alignment.center,
                child: const Text('S', style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900,
                    fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Text(context.s.appName, style: TextStyle(
                color: _C.navy, fontWeight: FontWeight.w800,
                fontSize: 15, letterSpacing: 3.6)),
          ]),
          const SizedBox(height: 22),
          Text(context.s.createAccount, style: TextStyle(
              color: _C.navy, fontSize: 38,
              fontWeight: FontWeight.w800, height: 1.13,
              letterSpacing: -0.9)),
          const SizedBox(height: 8),
          Text(context.s.registerSubtitle,
              style: TextStyle(color: _C.steel, fontSize: 14)),
        ]),
      ),
    );
  }

  // ─── Stepper ──────────────────────────────────
  List<String> get _stepLabels => [context.s.stepInfo, context.s.stepPhone, context.s.stepLogin, context.s.stepEmail];
  static const _stepIcons  = [
    Icons.person_outline_rounded,
    Icons.phone_outlined,
    Icons.lock_outline_rounded,
    Icons.mail_outline_rounded,
  ];

  Widget _buildStepper() {
    
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.15, .65, curve: Curves.easeOut)),
      child: Column(children: [
        // Progress track
        Stack(children: [
          Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 17),
            decoration: BoxDecoration(
              color: _C.stepIdle,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeInOut,
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 17),
            width: (MediaQuery.of(context).size.width - 56 - 34) *
                (_step / 3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFF8A3D), Color(0xFFFF6A2B)]),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        // Step circles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(4, (i) {
            final isDone   = i < _step;
            final isActive = i == _step;
            return Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOut,
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: (isDone || isActive) ? _C.accent : _C.fieldBg,
                    border: Border.all(
                      color: (isDone || isActive) ? _C.accent : _C.fieldBorder,
                      width: 1.2,
                    ),
                    boxShadow: isActive ? [BoxShadow(
                      color: _C.accent.withOpacity(.40),
                      blurRadius: 16, offset: const Offset(0, 6),
                    )] : [],
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : _stepIcons[i],
                    size: 17,
                    color: (isDone || isActive) ? Colors.white : _C.steel,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _stepLabels[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? _C.navy
                        : (isDone ? _C.accent : _C.steel),
                    letterSpacing: .3,
                  ),
                ),
              ],
            );
          }),
        ),
      ]),
    );
  }

  // ─── Step content ─────────────────────────────
  Widget _buildStepContent() {
    return FadeTransition(
      opacity: _stepFade,
      child: SlideTransition(
        position: _stepSlide,
        child: AnimatedSwitcher(
          duration: Duration.zero,
          child: KeyedSubtree(
            key: ValueKey(_step),
            child: _stepBody(),
          ),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0: return _buildStep1();
      case 1: return _buildOtpStep(
          title: context.s.verifyPhone,
          subtitle: context.s.phoneOtpSubtitle,
          controllers: _phoneOtp, focusNodes: _phoneOtpFocus,
          onBack: _onBack, onSubmit: _onNext);
      case 2: return _buildStep3();
      case 3: return _buildOtpStep(
          title: context.s.verifyEmail,
          subtitle: context.s.emailOtpSubtitle,
          controllers: _emailOtp, focusNodes: _emailOtpFocus,
          onBack: _onBack, onSubmit: _onNext);
      default: return const SizedBox();
    }
  }

  // ─── Step 1: Basic Info ───────────────────────
  Widget _buildStep1() {
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.s.basicInfo, style: TextStyle(
            color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 22),
        Row(children: [
          Expanded(child: _field(
              label: context.s.firstName, hint: context.s.firstNameHint,
              ctrl: _firstCtrl, focus: _firstFocus,
              icon: Icons.badge_outlined)),
          const SizedBox(width: 14),
          Expanded(child: _field(
              label: context.s.lastName, hint: context.s.lastNameHint,
              ctrl: _lastCtrl, focus: _lastFocus,
              icon: Icons.badge_outlined)),
        ]),
        const SizedBox(height: 16),
        
        _field(
          label: context.s.nationalId,
          hint: "9XXXXXXXX", 
          ctrl: _idCtrl, 
          focus: _idFocus, 
          icon: Icons.credit_card_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please enter National ID ,or passport number"; // رسالة في حال كان الحقل فارغاً
            }
            if (value.length < 8) {
              return "The national number or passport number must be at least 8 digits"; // الشرط المطلوب
            }
            return null;
          },
        ),
const SizedBox(height: 16),
        _dateField(),
        const SizedBox(height: 16),
        _field(label: context.s.mobile, hint: context.s.mobileHint,
            ctrl: _mobileCtrl, focus: _mobileFocus,
            keyboardType: TextInputType.phone,
            icon: Icons.phone_outlined,
            validator: (value) {
                if (value == null || value.isEmpty) {
                  return "Please enter your phone number";
                }
                if (value.length < 9) {
                  return "Phone number must be at least 9 digits";
                }
                return null;
              },
            ),
        const SizedBox(height: 26),
        _primaryBtn(label: context.s.nextSendOtp, onTap: _onNext),
      ],
    );
  }

  // ─── Step 3: Login details ────────────────────
  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.s.setLoginDetails, style: TextStyle(
            color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 22),
        _field(label: context.s.emailLabel, hint: context.s.emailHint,
            ctrl: _emailCtrl, focus: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            icon: Icons.mail_outline_rounded),
        const SizedBox(height: 16),
        _field(label: context.s.passwordLabel, hint: '••••••••',
            ctrl: _passCtrl, focus: _passFocus,
            obscure: _obscurePass,
            icon: Icons.lock_outline_rounded,
            suffix: GestureDetector(
              onTap: () => setState(() => _obscurePass = !_obscurePass),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  _obscurePass
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  key: ValueKey(_obscurePass),
                  size: 18, color: _C.steel),
              ),
            )),
        const SizedBox(height: 16),
        _field(label: context.s.confirmPassword, hint: '••••••••',
            ctrl: _confCtrl, focus: _confFocus,
            obscure: _obscureConf,
            icon: Icons.lock_reset_outlined,
            suffix: GestureDetector(
              onTap: () => setState(() => _obscureConf = !_obscureConf),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  _obscureConf
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  key: ValueKey(_obscureConf),
                  size: 18, color: _C.steel),
              ),
            )),
        const SizedBox(height: 18),
        // Terms checkbox
        GestureDetector(
          onTap: () => setState(() => _termsChecked = !_termsChecked),
          child: Row(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 20, height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: _termsChecked ? _C.accent : _C.fieldBg,
                border: Border.all(
                  color: _termsChecked ? _C.accent : _C.fieldBorder,
                  width: 1.4),
              ),
              child: _termsChecked
                  ? const Icon(Icons.check_rounded,
                      size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(child: Row(children: [
              Text(context.s.agreeToTerms,
                  style: TextStyle(fontSize: 13, color: _C.steel)),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => const TermsPage(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                        SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic)),
                          child: child,
                        ),
                    transitionDuration: const Duration(milliseconds: 380),
                  ),
                ),
                child: Text(context.s.termsLink,
                    style: TextStyle(
                        color: _C.navyMid,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        decoration: TextDecoration.underline,
                        decorationColor: _C.navyMid)),
              ),
            ])),
          ]),
        ),
        const SizedBox(height: 26),
        Row(children: [
          _secondaryBtn(label: context.s.back, onTap: _onBack),
          const SizedBox(width: 12),
          Expanded(child: _primaryBtn(label: context.s.signUpBtn, onTap: _onNext)),
        ]),
      ],
    );
  }

  // ─── OTP step (reused for phone & email) ──────
  Widget _buildOtpStep({
    required String title,
    required String subtitle,
    required List<TextEditingController> controllers,
    required List<FocusNode> focusNodes,
    required VoidCallback onBack,
    required VoidCallback onSubmit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(
            color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(subtitle, style: TextStyle(color: _C.steel, fontSize: 13.5)),
        const SizedBox(height: 30),
        // OTP boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (i) => _otpBox(
              ctrl: controllers[i], focus: focusNodes[i],
              onChanged: (v) {
                if (v.length == 1 && i < 5) {
                  FocusScope.of(context).requestFocus(focusNodes[i + 1]);
                } else if (v.isEmpty && i > 0) {
                  FocusScope.of(context).requestFocus(focusNodes[i - 1]);
                }
              })),
        ),
        const SizedBox(height: 16),
        Center(child: GestureDetector(
          onTap: () async {
            final auth = Provider.of<AuthProvider>(context, listen: false);
              final userData = {
                "fullname": "${_firstCtrl.text.trim()} ${_lastCtrl.text.trim()}",
                "email": _emailCtrl.text.trim().toLowerCase(),
                "nationalityid": _idCtrl.text.trim(),
                "mobile": _mobileCtrl.text.trim(),
                "birthdate": _birthdate!.toIso8601String().split('T')[0],
                "password": _passCtrl.text,
              };
              final error = await auth.initiateRegister(userData);
              if (error == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("A new code has been sent!")));
              }
            },
          child: Text(context.s.resendCode, style: TextStyle(
              color: _C.navyMid, fontSize: 13,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: _C.navyMid)),
        )),
        const SizedBox(height: 28),
        Row(children: [
          _secondaryBtn(label: context.s.back, onTap: onBack),
          const SizedBox(width: 12),
          Expanded(child: _primaryBtn(label: context.s.submit, onTap: onSubmit)),
        ]),
      ],
    );
  }

  // ─── OTP single box ───────────────────────────
  Widget _otpBox({
    required TextEditingController ctrl,
    required FocusNode focus,
    required ValueChanged<String> onChanged,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: _FocusNotifier(focus),
      builder: (context, isFocused, child) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44, height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isFocused ? Colors.white : _C.fieldBg,
          border: Border.all(
            color: isFocused ? _C.focusBorder : _C.fieldBorder,
            width: isFocused ? 1.5 : 1.0),
          boxShadow: isFocused ? [BoxShadow(
            color: _C.focusBorder.withOpacity(.14),
            blurRadius: 12, spreadRadius: 2)] : [],
        ),
        child: TextField(
          controller: ctrl,
          focusNode: focus,
          onChanged: onChanged,
          maxLength: 1,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w700,
              color: _C.navy),
          cursorColor: _C.focusBorder,
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  // ─── Date field ───────────────────────────────
  Widget _dateField() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.s.birthdate, style: TextStyle(
          fontSize: 10.5, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.5)),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _birthdate ?? DateTime(1995),
            firstDate: DateTime(1920),
            lastDate: DateTime.now(),
            builder: (ctx, child) => Theme(
              data: Theme.of(ctx).copyWith(
                colorScheme: ColorScheme.light(
                  primary: _C.accent,
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: _C.navy,
                ),
              ),
              child: child!,
            ),
          );
          if (picked != null) setState(() => _birthdate = picked);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: _C.fieldBg,
            border: Border.all(color: _C.fieldBorder, width: 1.0),
            boxShadow: [BoxShadow(
              color: const Color(0xFF3A6EA5).withOpacity(.06),
              blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(children: [
            Icon(Icons.calendar_today_outlined, size: 17, color: _C.steel),
            const SizedBox(width: 10),
            Text(
              _birthdate == null
                  ? context.s.birthdateHint
                  : '${_birthdate!.day.toString().padLeft(2, '0')} / '
                    '${_birthdate!.month.toString().padLeft(2, '0')} / '
                    '${_birthdate!.year}',
              style: TextStyle(
                  fontSize: 15,
                  color: _birthdate == null
                      ? _C.steel.withOpacity(.55)
                      : _C.navy,
                  fontWeight: FontWeight.w500),
            ),
          ]),
        ),
      ),
    ]);
  }

  // ─── Reusable field ───────────────────────────
  Widget _field({
    required String label,
    required String hint,
    required TextEditingController ctrl,
    required FocusNode focus,
    bool obscure = false,
    IconData? icon,
    TextInputType? keyboardType,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: _FocusNotifier(focus),
      builder: (context, isFocused, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(
              fontSize: 10.5, fontWeight: FontWeight.w700,
              color: isFocused ? _C.navyMid : _C.steel,
              letterSpacing: 1.5)),
          const SizedBox(height: 7),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isFocused ? Colors.white : _C.fieldBg,
              border: Border.all(
                color: isFocused ? _C.focusBorder : _C.fieldBorder,
                width: isFocused ? 1.5 : 1.0),
              boxShadow: isFocused ? [BoxShadow(
                color: _C.focusBorder.withOpacity(.13),
                blurRadius: 14, spreadRadius: 2,
                offset: const Offset(0, 3))] : [BoxShadow(
                color: const Color(0xFF3A6EA5).withOpacity(.06),
                blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: TextFormField(
              controller: ctrl,
              focusNode: focus,
              obscureText: obscure,
              keyboardType: keyboardType,
              validator: validator,
              style: TextStyle(fontSize: 15, color: _C.navy,
                  fontWeight: FontWeight.w500),
              cursorColor: _C.focusBorder,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                    color: _C.steel.withOpacity(.50), fontSize: 15,
                    fontWeight: FontWeight.w400),
                prefixIcon: icon != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 13, right: 9),
                        child: Icon(icon, size: 17,
                            color: isFocused ? _C.focusBorder : _C.steel))
                    : null,
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: suffix != null
                    ? Padding(padding: const EdgeInsets.only(right: 13),
                        child: suffix)
                    : null,
                suffixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 15),
                border: InputBorder.none,
                filled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Primary button ───────────────────────────
  Widget _primaryBtn({
    required String label,
    required VoidCallback onTap,
  }) {
    final auth = Provider.of<AuthProvider>(context);
    return AnimatedBuilder(
      animation: _btnScale,
      builder: (_, child) =>
          Transform.scale(scale: _btnScale.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _btnCtrl.forward(),
        onTapUp: (_) { _btnCtrl.reverse(); onTap(); },
        onTapCancel: () => _btnCtrl.reverse(),
        child: Container(
          width: double.infinity, height: 54,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity(.42),
              blurRadius: 26, offset: const Offset(0, 11))],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: auth.isLoading
                ? const SizedBox(key: ValueKey('ld'), width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white)))
                : Text(key: ValueKey(label), label, style: const TextStyle(
                    color: Colors.white, fontSize: 15,
                    fontWeight: FontWeight.w700, letterSpacing: .3)),
          ),
        ),
      ),
    );
  }

  // ─── Secondary button ─────────────────────────
  Widget _secondaryBtn({
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90, height: 54,
        decoration: BoxDecoration(
          color: _C.fieldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.fieldBorder, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Text(label, style: TextStyle(
            color: _C.navyMid, fontSize: 14,
            fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showSetupPinDialog(BuildContext context, String email, String pass) {
  final List<TextEditingController> ctrls = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> nodes = List.generate(4, (_) => FocusNode());

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("ضبط الرمز السري", textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("اختر 4 أرقام للدخول السريع", style: TextStyle(fontSize: 13)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (i) => SizedBox(
              width: 45,
              child: TextField(
                controller: ctrls[i],
                focusNode: nodes[i],
                obscureText: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                maxLength: 1,
                decoration: InputDecoration(
                  counterText: "",
                  filled: true,
                  fillColor: const Color(0xFFF0F6FF),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                onChanged: (v) {
                  if (v.isNotEmpty && i < 3) nodes[i + 1].requestFocus();
                },
              ),
            )),
          ),
          const SizedBox(height: 25),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6A2B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 45),
            ),
            onPressed: () async {
              final pin = ctrls.map((c) => c.text).join();
              if (pin.length == 4) {
                await context.read<AuthProvider>().enablePIN(email, pass, pin);
                Navigator.pop(ctx); // إغلاق الديالوج
                Navigator.pop(context); // العودة للـ Login
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم تفعيل الرمز السري بنجاح!")));
              }
            },
            child: const Text("حفظ الرمز", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ),
  );
}

}

// ─────────────────────────────────────────────
// FocusNode → ValueListenable helper
// ─────────────────────────────────────────────
class _FocusNotifier extends ValueNotifier<bool> {
  final FocusNode _node;
  _FocusNotifier(this._node) : super(_node.hasFocus) {
    _node.addListener(_update);
  }
  void _update() => value = _node.hasFocus;
  @override
  void dispose() { _node.removeListener(_update); super.dispose(); }
}