import 'package:flutter/material.dart';
import '../../core/auth_provider.dart';
import '../../shared/app_language.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────
// Design tokens (shared with login / register)
// ─────────────────────────────────────────────
class _C {
  static const navy        = Color(0xFF1A3A5C);
  static const navyMid     = Color(0xFF2D5480);
  static const steel       = Color(0xFF4A7BA8);
  static const accent      = Color(0xFFFF6A2B);
  static const fieldBg     = Color(0xFFF0F6FF);
  static const fieldBorder = Color(0xFFCCDEF5);
  static const focusBorder = Color(0xFF4A90D9);
  static const stepIdle    = Color(0xFFDDE7FF);
}

// ─────────────────────────────────────────────
// Background painter (same light airy blobs)
// ─────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void blob(Offset c, double r, Color col, double op) {
      canvas.drawCircle(
        c, r,
        Paint()
          ..shader = RadialGradient(colors: [
            col.withOpacity(op),
            col.withOpacity(0),
          ]).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    blob(
      Offset(w * .85 + math.sin(t * math.pi * 2) * 18,
             h * .10 + math.cos(t * math.pi * 2) * 12),
      w * .55, const Color(0xFFFFD4B8), .68,
    );
    blob(
      Offset(w * .10 + math.cos(t * math.pi * 2 + 1.3) * 14,
             h * .80 + math.sin(t * math.pi * 2 + 1.3) * 18),
      w * .60, const Color(0xFFB8D8FF), .62,
    );
    blob(
      Offset(w * .18 + math.sin(t * math.pi * 2 + 2.1) * 10,
             h * .32 + math.cos(t * math.pi * 2 + 2.1) * 14),
      w * .32, const Color(0xFFD4CCFF), .42,
    );
    blob(
      Offset(w * .88 + math.cos(t * math.pi * 2 + 3.5) * 12,
             h * .68 + math.sin(t * math.pi * 2 + 3.5) * 16),
      w * .26, const Color(0xFFB8EDD8), .38,
    );

    final dots = [
      Offset(w * .06, h * .18), Offset(w * .94, h * .27),
      Offset(w * .12, h * .58), Offset(w * .90, h * .52),
      Offset(w * .48, h * .05), Offset(w * .74, h * .88),
    ];
    for (int i = 0; i < dots.length; i++) {
      final p = .5 + .5 * math.sin(t * math.pi * 2 + i * 1.1);
      canvas.drawCircle(
        dots[i], 2 + p * 1.2,
        Paint()..color = const Color(0xFF3A6EA5).withOpacity(.10 + p * .08),
      );
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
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
  void dispose() {
    _node.removeListener(_update);
    super.dispose();
  }
}

// ─────────────────────────────────────────────
// Forgot Password Page
// ─────────────────────────────────────────────
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with TickerProviderStateMixin {

  // ── Controllers ──
  late final AnimationController _bgCtrl;
  late final AnimationController _enterCtrl;
  late final AnimationController _stepCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _btnCtrl;

  late final Animation<double> _logoBounce;
  late final Animation<double> _btnScale;
  late       Animation<double> _stepFade;
  late       Animation<Offset>  _stepSlide;

  // ── Step state ──
  int  _step = 0; // 0=Email, 1=OTP, 2=Reset
  bool _slideForward = true;

  // ── Form ──
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confCtrl    = TextEditingController();
  final _emailFocus  = FocusNode();
  final _passFocus   = FocusNode();
  final _confFocus   = FocusNode();
  
  bool  _obscurePass = true;
  bool  _obscureConf = true;

  final List<TextEditingController> _otp =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocus =
      List.generate(6, (_) => FocusNode());


  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 8))
      ..repeat();

    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _stepCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 360));

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 850));
    _logoBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));

    _btnCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 110),
        reverseDuration: const Duration(milliseconds: 200));
    _btnScale = Tween<double>(begin: 1.0, end: 0.96).animate(
        CurvedAnimation(parent: _btnCtrl, curve: Curves.easeIn));

    _stepFade  = CurvedAnimation(parent: _stepCtrl, curve: Curves.easeOut);
    _stepSlide = Tween<Offset>(
      begin: const Offset(0.12, 0), end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _stepCtrl, curve: Curves.easeOutCubic));

    _logoCtrl.forward();
    Future.delayed(const Duration(milliseconds: 60), () {
      _enterCtrl.forward();
      _stepCtrl.forward();
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose(); _enterCtrl.dispose();
    _stepCtrl.dispose(); _logoCtrl.dispose(); _btnCtrl.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confCtrl.dispose();
    _emailFocus.dispose(); _passFocus.dispose(); _confFocus.dispose();
    for (final c in _otp) { c.dispose(); }
    for (final f in _otpFocus) { f.dispose(); }
    super.dispose();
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
    _stepCtrl..reset()..forward();
  }

  Future<void> _onNext() async {
    _btnCtrl.forward().then((_) => _btnCtrl.reverse());
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final email = _emailCtrl.text.trim();

    // الخطوة 0: إرسال الإيميل لطلب الكود
    if (_step == 0) {
      if (email.isEmpty) {
        _showError(context.s.fillAllField); return;
      }
      final error = await auth.initiateForgotPassword(email);
      if (error == null) {
        _goTo(1); // انتقل لخطوة الـ OTP
      } else {
        _showError(error);
      }
    } 
    // الخطوة 1: مجرد واجهة لجمع الـ OTP
    else if (_step == 1) {
      String otp = _otp.map((c) => c.text).join();
      if (otp.length < 6) {
        _showError("Please enter the full code."); return;
      }
     final error = await auth.verifyResetCode(email, otp);
      if (error == null) {
        _goTo(2); // إذا الكود صح، هسا السيرفر بيسمحلك تروح للخطوة اللي بعدها
      } else {
        _showError(error);
      }
    } 
    // الخطوة 2: إرسال كل البيانات للباك اند لتغيير الباسورد
    else if (_step == 2) {
      final otp = _otp.map((c) => c.text).join();
      final newPass = _passCtrl.text;
      
      if (newPass.isEmpty || _confCtrl.text.isEmpty) {
        _showError(context.s.fillAllField); return;
      }
      if (newPass != _confCtrl.text) {
        _showError(context.s.passwordMismatch); return;
      }

      final error = await auth.resetPassword(email, otp, newPass);
      if (error == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("The password has been successfully changed!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // العودة للـ Login
      } else {
        _showError(error);
      }
    }
  }

  void _onCancel() => Navigator.pop(context);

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
          CustomPaint(
              painter: _BgPainter(_bgCtrl.value), size: Size.infinite),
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
            const SizedBox(height: 32),
            _buildFooter(),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────
  Widget _buildHeader() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(0, .5, curve: Curves.easeOut)),
      child: SlideTransition(
        position: Tween<Offset>(
                begin: const Offset(0, .2), end: Offset.zero)
            .animate(CurvedAnimation(parent: _enterCtrl,
                curve: const Interval(0, .5, curve: Curves.easeOutCubic))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Back arrow + logo row
          Row(children: [
            GestureDetector(
              onTap: _onCancel,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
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
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: _C.accent,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [BoxShadow(
                    color: _C.accent.withOpacity(.36),
                    blurRadius: 18, offset: const Offset(0, 7))],
                ),
                alignment: Alignment.center,
                child: const Text('S', style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w900,
                    fontSize: 20)),
              ),
            ),
            const SizedBox(width: 11),
            Text(context.s.appName, style: TextStyle(
                color: _C.navy, fontWeight: FontWeight.w800,
                fontSize: 14, letterSpacing: 3.4)),
          ]),
          const SizedBox(height: 24),
          // Icon badge
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: _C.accent.withOpacity(.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _C.accent.withOpacity(.22), width: 1.2),
            ),
            child: Icon(Icons.lock_reset_rounded,
                size: 26, color: _C.accent),
          ),
          const SizedBox(height: 16),
          Text(context.s.forgotTitle, style: TextStyle(
              color: _C.navy, fontSize: 36,
              fontWeight: FontWeight.w800, height: 1.13,
              letterSpacing: -0.8)),
          const SizedBox(height: 8),
          Text(context.s.forgotSubtitle,
              style: TextStyle(color: _C.steel, fontSize: 14)),
        ]),
      ),
    );
  }

  // ─── 3-step stepper ───────────────────────────
  List<String> get _labels => [context.s.stepEmailFP, context.s.stepOtp, context.s.stepReset];
  static const _icons  = [
    Icons.mail_outline_rounded,
    Icons.vpn_key_outlined,
    Icons.lock_outline_rounded,
  ];

  Widget _buildStepper() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.15, .65, curve: Curves.easeOut)),
      child: Column(children: [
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
                (_step / 2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFFFF8A3D), Color(0xFFFF6A2B)]),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(3, (i) {
            final isDone   = i < _step;
            final isActive = i == _step;
            return Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
                width: 36, height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isDone || isActive) ? _C.accent : _C.fieldBg,
                  border: Border.all(
                    color: (isDone || isActive)
                        ? _C.accent : _C.fieldBorder,
                    width: 1.2),
                  boxShadow: isActive ? [BoxShadow(
                    color: _C.accent.withOpacity(.38),
                    blurRadius: 14, offset: const Offset(0, 5))] : [],
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : _icons[i],
                  size: 17,
                  color: (isDone || isActive) ? Colors.white : _C.steel,
                ),
              ),
              const SizedBox(height: 5),
              Text(_labels[i], style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive
                      ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? _C.navy
                      : (isDone ? _C.accent : _C.steel),
                  letterSpacing: .3)),
            ]);
          }),
        ),
      ]),
    );
  }

  // ─── Animated step wrapper ────────────────────
  Widget _buildStepContent() {
    return FadeTransition(
      opacity: _stepFade,
      child: SlideTransition(
        position: _stepSlide,
        child: KeyedSubtree(
          key: ValueKey(_step),
          child: _stepBody(),
        ),
      ),
    );
  }

  Widget _stepBody() {
    switch (_step) {
      case 0: return _buildStep0();
      case 1: return _buildStep1();
      case 2: return _buildStep2();
      default: return const SizedBox();
    }
  }

  // ─── Step 0: Enter email ──────────────────────
  Widget _buildStep0() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.s.enterEmail, style: TextStyle(
          color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 20),
      _field(
        label: context.s.emailLabel,
        hint: context.s.emailHint,
        ctrl: _emailCtrl,
        focus: _emailFocus,
        keyboardType: TextInputType.emailAddress,
        icon: Icons.mail_outline_rounded,
      ),
      const SizedBox(height: 26),
      Row(children: [
        _secondaryBtn(label: context.s.cancel, onTap: _onCancel),
        const SizedBox(width: 12),
        Expanded(child: _primaryBtn(label: context.s.verify, onTap: _onNext)),
      ]),
    ]);
  }

  // ─── Step 1: OTP ─────────────────────────────
  Widget _buildStep1() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.s.enterCode, style: TextStyle(
          color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(context.s.otpSentEmail,
          style: TextStyle(color: _C.steel, fontSize: 13.5)),
      const SizedBox(height: 28),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(6, (i) => _otpBox(
          ctrl: _otp[i],
          focus: _otpFocus[i],
          onChanged: (v) {
            if (v.length == 1 && i < 5) {
              FocusScope.of(context).requestFocus(_otpFocus[i + 1]);
            } else if (v.isEmpty && i > 0) {
              FocusScope.of(context).requestFocus(_otpFocus[i - 1]);
            }
          },
        )),
      ),
      const SizedBox(height: 14),
      Center(child: GestureDetector(
        onTap: () async {
          final auth = Provider.of<AuthProvider>(context, listen: false);
          final error = await auth.initiateForgotPassword(_emailCtrl.text.trim());
          if (error == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Verification code resent!")));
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
        _secondaryBtn(label: context.s.cancel, onTap: _onCancel),
        const SizedBox(width: 12),
        Expanded(child: _primaryBtn(label: context.s.verify, onTap: _onNext)),
      ]),
    ]);
  }

  // ─── Step 2: Reset password ───────────────────
  Widget _buildStep2() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.s.newPassword, style: TextStyle(
          color: _C.navy, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 20),
      _field(
        label: context.s.newPasswordLabel,
        hint: '••••••••',
        ctrl: _passCtrl,
        focus: _passFocus,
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
        ),
      ),
      const SizedBox(height: 16),
      _field(
        label: context.s.confirmPassword,
        hint: '••••••••',
        ctrl: _confCtrl,
        focus: _confFocus,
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
        ),
      ),
      const SizedBox(height: 26),
      Row(children: [
        _secondaryBtn(label: context.s.cancel, onTap: _onCancel),
        const SizedBox(width: 12),
        Expanded(child: _primaryBtn(label: context.s.save, onTap: _onNext)),
      ]),
    ]);
  }

  // ─── Footer ───────────────────────────────────
  Widget _buildFooter() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.7, 1.0, curve: Curves.easeOut)),
      child: Center(
        child: Text.rich(
          TextSpan(
            style: TextStyle(fontSize: 12, color: _C.steel),
            children: [
              const TextSpan(text: '© 2026 SALAMEH  •  '),
              TextSpan(text: context.s.support,
                  style: TextStyle(
                      color: _C.navyMid, fontWeight: FontWeight.w600)),
              const TextSpan(text: '  •  '),
              TextSpan(text: context.s.privacy,
                  style: TextStyle(
                      color: _C.navyMid, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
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
          style: TextStyle(fontSize: 20,
              fontWeight: FontWeight.w700, color: _C.navy),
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

  // ─── Reusable text field ──────────────────────
  Widget _field({
    required String label,
    required String hint,
    required TextEditingController ctrl,
    required FocusNode focus,
    bool obscure = false,
    IconData? icon,
    TextInputType? keyboardType,
    Widget? suffix,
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
              boxShadow: isFocused
                  ? [BoxShadow(
                      color: _C.focusBorder.withOpacity(.13),
                      blurRadius: 14, spreadRadius: 2,
                      offset: const Offset(0, 3))]
                  : [BoxShadow(
                      color: const Color(0xFF3A6EA5).withOpacity(.06),
                      blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: TextField(
              controller: ctrl,
              focusNode: focus,
              obscureText: obscure,
              keyboardType: keyboardType,
              style: TextStyle(fontSize: 15, color: _C.navy,
                  fontWeight: FontWeight.w500),
              cursorColor: _C.focusBorder,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                    color: _C.steel.withOpacity(.50),
                    fontSize: 15, fontWeight: FontWeight.w400),
                prefixIcon: icon != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 13, right: 9),
                        child: Icon(icon, size: 17,
                            color: isFocused ? _C.focusBorder : _C.steel))
                    : null,
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                suffixIcon: suffix != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: 13),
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
                ? const SizedBox(
                    key: ValueKey('ld'), width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5,
                        valueColor:
                            AlwaysStoppedAnimation(Colors.white)))
                : Text(key: ValueKey(label), label,
                    style: const TextStyle(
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

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

}