import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/auth_provider.dart';
import '../admin/admin_home_page.dart';
import '../paramedic/paramedic_home_page.dart';
import '../user/user_home_page.dart';
import '../../shared/app_language.dart';

import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'register_page.dart';
import 'forgot_password_page.dart';


// ─────────────────────────────────────────────
// Background painter — light airy blobs
// ─────────────────────────────────────────────
class _BackgroundPainter extends CustomPainter {
  final double t;
  _BackgroundPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft peach/warm blob — top right
    final b1 = Offset(
      w * 0.85 + math.sin(t * 2 * math.pi) * 20,
      h * 0.10 + math.cos(t * 2 * math.pi) * 14,
    );
    canvas.drawCircle(
      b1,
      w * 0.58,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFFFD4B8).withOpacity(0.70),
          const Color(0xFFFFBD99).withOpacity(0.0),
        ]).createShader(Rect.fromCircle(center: b1, radius: w * 0.58)),
    );

    // Soft sky-blue blob — bottom left
    final b2 = Offset(
      w * 0.10 + math.cos(t * 2 * math.pi + 1.3) * 16,
      h * 0.80 + math.sin(t * 2 * math.pi + 1.3) * 20,
    );
    canvas.drawCircle(
      b2,
      w * 0.62,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFB8D8FF).withOpacity(0.65),
          const Color(0xFF90C2FF).withOpacity(0.0),
        ]).createShader(Rect.fromCircle(center: b2, radius: w * 0.62)),
    );

    // Lavender accent — mid left
    final b3 = Offset(
      w * 0.18 + math.sin(t * 2 * math.pi + 2.1) * 12,
      h * 0.32 + math.cos(t * 2 * math.pi + 2.1) * 16,
    );
    canvas.drawCircle(
      b3,
      w * 0.35,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFD4CCFF).withOpacity(0.45),
          const Color(0xFFBDB5FF).withOpacity(0.0),
        ]).createShader(Rect.fromCircle(center: b3, radius: w * 0.35)),
    );

    // Mint accent — bottom right
    final b4 = Offset(
      w * 0.88 + math.cos(t * 2 * math.pi + 3.5) * 14,
      h * 0.70 + math.sin(t * 2 * math.pi + 3.5) * 18,
    );
    canvas.drawCircle(
      b4,
      w * 0.28,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFB8EDD8).withOpacity(0.40),
          const Color(0xFF90DDB8).withOpacity(0.0),
        ]).createShader(Rect.fromCircle(center: b4, radius: w * 0.28)),
    );

    // Subtle floating dots
    final dots = [
      Offset(w * 0.06, h * 0.18),
      Offset(w * 0.94, h * 0.28),
      Offset(w * 0.12, h * 0.60),
      Offset(w * 0.90, h * 0.55),
      Offset(w * 0.48, h * 0.06),
      Offset(w * 0.75, h * 0.88),
    ];
    for (int i = 0; i < dots.length; i++) {
      final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi + i * 1.1);
      canvas.drawCircle(
        dots[i],
        2.0 + pulse * 1.2,
        Paint()
          ..color = const Color(0xFF3A6EA5).withOpacity(0.10 + pulse * 0.08),
      );
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
// Login Page
// ─────────────────────────────────────────────
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  late final AnimationController _bgCtrl;
  late final AnimationController _enterCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _btnCtrl;

  late final Animation<double> _logoFade;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleFade;
  late final Animation<double> _field1Fade;
  late final Animation<Offset> _field1Slide;
  late final Animation<double> _field2Fade;
  late final Animation<Offset> _field2Slide;
  late final Animation<double> _forgotFade;
  late final Animation<double> _btnFade;
  late final Animation<Offset> _btnSlide;
  late final Animation<double> _signupFade;
  late final Animation<double> _logoBounce;
  late final Animation<double> _btnScale;

  bool _obscurePassword = true;

  final _emailCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _emailFocus = FocusNode();
  final _passFocus  = FocusNode();


  // Design tokens — light formal palette
  static const _navy      = Color(0xFF1A3A5C);   // primary text
  static const _navyMid   = Color(0xFF2D5480);   // secondary text
  static const _steel     = Color(0xFF4A7BA8);   // muted / hint
  static const _accent    = Color(0xFFFF6A2B);   // CTA orange (kept)
  static const _fieldBg   = Color(0xFFF0F6FF);   // input fill
  static const _fieldBorder = Color(0xFFCCDEF5); // input border
  static const _focusBorder = Color(0xFF4A90D9); // focus ring

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
    context.read<AuthProvider>().loadBiometricStatus();
  });

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _logoBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut),
    );

    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _btnScale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _btnCtrl, curve: Curves.easeIn),
    );

    _logoFade     = _fade(0.00, 0.30);
    _logoSlide    = _slide(0.00, 0.35);
    _titleFade    = _fade(0.15, 0.45);
    _titleSlide   = _slide(0.15, 0.45);
    _subtitleFade = _fade(0.25, 0.52);
    _field1Fade   = _fade(0.35, 0.62);
    _field1Slide  = _slide(0.35, 0.62);
    _field2Fade   = _fade(0.45, 0.72);
    _field2Slide  = _slide(0.45, 0.72);
    _forgotFade   = _fade(0.55, 0.78);
    _btnFade      = _fade(0.62, 0.88);
    _btnSlide     = _slide(0.62, 0.88);
    _signupFade   = _fade(0.72, 1.00);

    _logoCtrl.forward();
    Future.delayed(const Duration(milliseconds: 60), _enterCtrl.forward);
  }

  Animation<double> _fade(double s, double e) => CurvedAnimation(
        parent: _enterCtrl,
        curve: Interval(s, e, curve: Curves.easeOut),
      );

  Animation<Offset> _slide(double s, double e) =>
      Tween<Offset>(begin: const Offset(0, 0.26), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _enterCtrl,
          curve: Interval(s, e, curve: Curves.easeOutCubic),
        ),
      );

  @override
  void dispose() {
    _bgCtrl.dispose();
    _enterCtrl.dispose();
    _logoCtrl.dispose();
    _btnCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    _btnCtrl.forward().then((_) => _btnCtrl.reverse());

    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      _showError(context.s.fillAllField); //
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final error = await auth.login(email: email, password: password, resetBioLock: true,);

    if (error == null) {
      final role = auth.session?.role;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
      } else if (role == 'paramedic') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ParamedicHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
      }
    } else {
      // تحويل الخطأ لـ lowercase لضمان التطابق
      final lowerError = error.toLowerCase();

      // 1. فحص المسعف المعطل (يجب أن يحتوي النص على paramedic و disabled)
      if (lowerError.contains("paramedic") && lowerError.contains("disabled")) {
        _showError("Your account has been disabled, please contact the administrator.");
      } 
      // 2. فحص المواطن المعطل (يحتوي على disabled فقط)
      else if (lowerError.contains("disabled")) {
        _showReactivationDialog(email, password);
      } 
      // 3. فحص المسعف اللي بانتظار موافقة (Pending)
      else if (lowerError.contains("pending")) {
        _showError("Your account is pending approval from the administrator.");
      }
      // 4. أي خطأ آخر
      else {
        _showError(error);
      }
    }
    }

  void _showReactivationDialog(String email, String pass) {
    final idCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تفعيل الحساب"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("حسابك مسجل ولكنه غير مفعل، يرجى إدخال الرقم الوطني لتفعيله ودخول النظام."),
            const SizedBox(height: 15),
            TextField(
              controller: idCtrl,
              decoration: const InputDecoration(
                hintText: "الرقم الوطني",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("إلغاء")),
          ElevatedButton(
            onPressed: () async {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              final err = await auth.login(
                email: email, 
                password: pass, 
                nationalId: idCtrl.text.trim(), 
              );
              if (mounted) Navigator.pop(ctx);
              if (err == null) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
              } else {
                _showError(err);
              }
            },
            child: const Text("تفعيل ودخول"),
          ),
        ],
      ),
    );
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: true,
        body: AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, child) => Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFEEF5FF),
                      Color(0xFFF5F9FF),
                      Color(0xFFEDF4FF),
                      Color(0xFFF8F6FF),
                    ],
                    stops: [0.0, 0.35, 0.70, 1.0],
                  ),
                ),
              ),
              CustomPaint(
                painter: _BackgroundPainter(_bgCtrl.value),
                size: Size.infinite,
              ),
              SafeArea(child: _buildContent()),
            ],
          ),
        ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              _buildLangToggle(),
              const SizedBox(height: 32),
              _buildLogo(),
              const SizedBox(height: 48),
              _buildTitle(),
              const SizedBox(height: 44),
              _buildFields(),
              const SizedBox(height: 34),
              _buildButton(),
              const SizedBox(height: 26),
              _buildSignup(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Language toggle ────────────────────────────
  Widget _buildLangToggle() {
    return FadeTransition(
      opacity: _logoFade,
      child: Align(
        alignment: Alignment.centerRight,
        child: GestureDetector(
          onTap: () { context.read<LanguageNotifier>().toggle(); setState(() {}); },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: _fieldBg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _fieldBorder, width: 1.2),
              boxShadow: [BoxShadow(
                color: const Color(0xFF3A6EA5).withOpacity(.07),
                blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _langChip('EN', !context.isArabic),
                const SizedBox(width: 4),
                _langChip('AR', context.isArabic),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _langChip(String label, bool active) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: active ? _accent : Colors.transparent,
        borderRadius: BorderRadius.circular(26),
        boxShadow: active ? [BoxShadow(
          color: _accent.withOpacity(.35),
          blurRadius: 10, offset: const Offset(0, 3))] : [],
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : _steel,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: .5,
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return SlideTransition(
      position: _logoSlide,
      child: FadeTransition(
        opacity: _logoFade,
        child: Row(
          children: [
            ScaleTransition(
              scale: _logoBounce,
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.38),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'S',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 23,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Text(
              'SALAMEH',
              style: TextStyle(
                color: _navy,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 3.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SlideTransition(
          position: _titleSlide,
          child: FadeTransition(
            opacity: _titleFade,
            child: Text(
              context.s.welcomeBack,
              style: TextStyle(
                color: _navy,
                fontSize: 42,
                fontWeight: FontWeight.w800,
                height: 1.13,
                letterSpacing: -1.0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        FadeTransition(
          opacity: _subtitleFade,
          child: Text(
            context.s.loginSubtitle,
            style: TextStyle(
              color: _steel,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFields() {
    return Column(
      children: [
        SlideTransition(
          position: _field1Slide,
          child: FadeTransition(
            opacity: _field1Fade,
            child: _buildField(
              label: context.s.emailLabel,
              hint: context.s.emailHint,
              controller: _emailCtrl,
              focusNode: _emailFocus,
              keyboardType: TextInputType.emailAddress,
              icon: Icons.mail_outline_rounded,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SlideTransition(
          position: _field2Slide,
          child: FadeTransition(
            opacity: _field2Fade,
            child: _buildField(
              label: context.s.passwordLabel,
              hint: '••••••••',
              controller: _passCtrl,
              focusNode: _passFocus,
              obscure: _obscurePassword,
              icon: Icons.lock_outline_rounded,
              suffix: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    key: ValueKey(_obscurePassword),
                    size: 18,
                    color: _steel,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeTransition(
          opacity: _forgotFade,
          child: Row(
            children: [
              _biometricBtn(
                icon: Icons.face_outlined,
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  if (prefs.getString('auth_method') == 'biometric') {
                    _handleBiometricLogin();
                  } else {
                    _showError("بصمة الوجه غير مفعلة، الرجاء استخدام وسيلة الدخول الخاصة بك");
                  }
                },
              ),
              const SizedBox(width: 10),
              _biometricBtn(
  icon: Icons.grid_view_rounded,
  onTap: () async {
    final auth = context.read<AuthProvider>();
    final prefs = await SharedPreferences.getInstance();
    
    if (prefs.getString('auth_method') != 'pin') {
      _showError("الرمز السري غير مفعل");
      return;
    }
    if (auth.isPinLocked) {
      _showError("تم قفل الرمز السري لكثرة المحاولات. يرجى الدخول بالإيميل وكلمة المرور.");
      return;
    }
    _showPinLoginDialog(context);
  },
),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        const ForgotPasswordPage(),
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
                child: Text(
                  context.s.forgotPassword,
                  style: TextStyle(
                    color: _navyMid,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required FocusNode focusNode,
    bool obscure = false,
    IconData? icon,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: _FocusNotifier(focusNode),
      builder: (context, isFocused, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isFocused ? _navyMid : _steel,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isFocused ? Colors.white : _fieldBg,
                border: Border.all(
                  color: isFocused ? _focusBorder : _fieldBorder,
                  width: isFocused ? 1.5 : 1.0,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: _focusBorder.withOpacity(0.14),
                          blurRadius: 14,
                          spreadRadius: 2,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: const Color(0xFF3A6EA5).withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                obscureText: obscure,
                keyboardType: keyboardType,
                style: TextStyle(
                  fontSize: 15,
                  color: _navy,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: _focusBorder,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    color: _steel.withOpacity(0.55),
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                  prefixIcon: icon != null
                      ? Padding(
                          padding: const EdgeInsets.only(left: 14, right: 10),
                          child: Icon(
                            icon,
                            size: 18,
                            color: isFocused ? _focusBorder : _steel,
                          ),
                        )
                      : null,
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                  suffixIcon: suffix != null
                      ? Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: suffix,
                        )
                      : null,
                  suffixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildButton() {
    return SlideTransition(
      position: _btnSlide,
      child: FadeTransition(
        opacity: _btnFade,
        child: AnimatedBuilder(
          animation: _btnScale,
          builder: (_, child) =>
              Transform.scale(scale: _btnScale.value, child: child),
          child: GestureDetector(
            onTapDown: (_) => _btnCtrl.forward(),
            onTapUp: (_) {
              _btnCtrl.reverse();
              _onLogin();
            },
            onTapCancel: () => _btnCtrl.reverse(),
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.45),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: context.watch<AuthProvider>().isLoading
                    ? const SizedBox(
                        key: ValueKey('loader'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        key: ValueKey('label'),
                        context.s.loginBtn,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _biometricBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _fieldBg,
              border: Border.all(color: _fieldBorder, width: 1.3),
              boxShadow: [BoxShadow(
                color: const Color(0xFF3A6EA5).withOpacity(.07),
                blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Icon(icon, size: 20, color: _navyMid),
          ),
        ],
      ),
    );
  }


  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<void> _handleBiometricLogin() async {
  final auth = context.read<AuthProvider>();

  if (auth.isBiometricLocked) {
    _showError("تم قفل البصمة لكثرة المحاولات. يرجى الدخول بالإيميل وكلمة المرور.");
    return;
  }

  final List<BiometricType> availableBiometrics = await _localAuth.getAvailableBiometrics();
  String reason = 'استخدم بصمة الوجه للدخول إلى سلامة';
  if (!availableBiometrics.contains(BiometricType.face)) {
    reason = 'استخدم البصمة المتاحة للدخول إلى سلامة';
  }

  bool authenticated = await _localAuth.authenticate(
    localizedReason: reason,
    options: const AuthenticationOptions(
      stickyAuth: false, 
      biometricOnly: true,
    ),
  );

  if (authenticated) {
    if (!mounted) return;
    
    final error = await auth.loginWithBiometrics();

    if (error == null) {
      
      final role = auth.session?.role;
      
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
      } else if (role == 'paramedic') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ParamedicHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
      }
    } else {
      _showError(error);
    }
  } else {
    await auth.handleFailedAttempt(); //
    if (auth.isBiometricLocked) {
      _showError("تم قفل البصمة. يجب الدخول يدوياً لتفعيلها مرة أخرى.");
    }
  }
}

void _showPinLoginDialog(BuildContext context) {
  final List<TextEditingController> controllers = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(4, (_) => FocusNode());

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("أدخل الرمز السري", textAlign: TextAlign.center, 
        style: TextStyle(color: Color(0xFF1A3A5C), fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("الرجاء إدخال الرمز المكون من 4 أرقام", style: TextStyle(fontSize: 13, color: Colors.grey)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) => SizedBox(
              width: 45,
              child: TextField(
                controller: controllers[index],
                focusNode: focusNodes[index],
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
                onChanged: (value) {
                  if (value.isNotEmpty && index < 3) {
                    focusNodes[index + 1].requestFocus();
                  }
                  if (value.length == 1 && index == 3) {
                    final pin = controllers.map((c) => c.text).join();
                    _processPinLogin(context, pin);
                  }
                },
              ),
            )),
          ),
        ],
      ),
    ),
  );
}

Future<void> _processPinLogin(BuildContext context, String pin) async {
  final auth = context.read<AuthProvider>();
  final error = await auth.loginWithPIN(pin);
  
  if (error == null) {
    if (!mounted) return;
    Navigator.pop(context);
    final role = auth.session?.role;
    if (role == 'admin') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
    } else if (role == 'paramedic') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ParamedicHomePage()));
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomePage()));
    }
  } else {
    await auth.handleFailedAttempt(isPin: true);
    
    if (auth.isPinLocked) {
      Navigator.pop(context); 
      _showError("تم قفل الرمز السري. يجب الدخول يدوياً لتفعيله مرة أخرى.");
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.redAccent));
    }
  }
}

  Widget _buildSignup() {
    return FadeTransition(
      opacity: _signupFade,
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${context.s.noAccount}  ',
              style: TextStyle(fontSize: 14, color: _steel),
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const RegisterPage(),
                  transitionsBuilder: (context_, animation, secondaryAnimation, child) =>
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
              child: Text(
                context.s.signUp,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _navyMid,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }
}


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