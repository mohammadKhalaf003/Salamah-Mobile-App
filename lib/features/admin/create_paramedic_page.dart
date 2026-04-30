import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import 'dart:math' as math;



// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy = Color(0xFF1A3A5C);
  static const navyMid = Color(0xFF2D5480);
  static const steel = Color(0xFF4A7BA8);
  static const accent = Color(0xFFFF6A2B);
  static const accentLight = Color(0xFFFFF0E8);
  static const fieldBg = Color(0xFFF0F6FF);
  static const fieldBorder = Color(0xFFCCDEF5);
  static const focusBorder = Color(0xFF4A90D9);
  static const divider = Color(0xFFE8F0FA);
  static const green = Color(0xFF27AE60);
  static const greenBg = Color(0xFFF0FFF4);
  static const red = Color(0xFFE53E3E);
  static const redBg = Color(0xFFFFF5F5);
}

// ─────────────────────────────────────────────
// Background (same as other pages)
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
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              col.withOpacity( op),
              col.withOpacity( 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    blob(
      Offset(w * .88 + math.sin(t * math.pi * 2) * 16, h * .08),
      w * .5,
      const Color(0xFFFFD4B8),
      .55,
    );
    blob(
      Offset(w * .08 + math.cos(t * math.pi * 2 + 1.3) * 12, h * .82),
      w * .55,
      const Color(0xFFB8D8FF),
      .50,
    );
    blob(
      Offset(w * .5, h * .4 + math.sin(t * math.pi * 2 + 2) * 10),
      w * .28,
      const Color(0xFFD4CCFF),
      .32,
    );
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

class _AnimatedBg extends StatefulWidget {
  const _AnimatedBg();
  @override
  State<_AnimatedBg> createState() => _AnimatedBgState();
}

class _AnimatedBgState extends State<_AnimatedBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ctrl,
    builder: (_, __) => CustomPaint(
      painter: _BgPainter(_ctrl.value),
      child: Container(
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
            stops: [0, .35, .70, 1],
          ),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────
// FocusNotifier helper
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
// Create Paramedic Page
// ─────────────────────────────────────────────
class CreateParamedicPage extends StatefulWidget {
  const CreateParamedicPage({super.key});
  @override
  State<CreateParamedicPage> createState() => _CreateParamedicPageState();
}

class _CreateParamedicPageState extends State<CreateParamedicPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;

  // Form controllers
  final _fullNameCtrl = TextEditingController();
  final _badgeIdCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _stationCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  // Focus nodes
  final _fullNameFocus = FocusNode();
  final _badgeIdFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _stationFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPassFocus = FocusNode();

  String _shift = 'Day Shift';
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  // OTP step
  bool _showOtp = false;
  final List<TextEditingController> _otpCtrls = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocus = List.generate(6, (_) => FocusNode());

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    for (final c in [
      _fullNameCtrl,
      _badgeIdCtrl,
      _emailCtrl,
      _phoneCtrl,
      _stationCtrl,
      _passwordCtrl,
      _confirmPassCtrl,
      ..._otpCtrls,
    ]) {
      c.dispose();
    }
    for (final f in [
      _fullNameFocus,
      _badgeIdFocus,
      _emailFocus,
      _phoneFocus,
      _stationFocus,
      _passwordFocus,
      _confirmPassFocus,
      ..._otpFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  // ── Validation ────────────────────────────────
  String? _validate() {
    if (_fullNameCtrl.text.trim().isEmpty) return 'Full name is required.';
    if (_badgeIdCtrl.text.trim().isEmpty) return 'Badge ID is required.';
    if (!_emailCtrl.text.contains('@')) return 'Enter a valid email.';
    if (_passwordCtrl.text.length < 6)
      return 'Password must be at least 6 characters.';
    final passRegex = RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[@#$])');
    if (!passRegex.hasMatch(_passwordCtrl.text)) {
      return 'Password needs uppercase, number & symbol (@#\$).';
    }
    if (_passwordCtrl.text != _confirmPassCtrl.text) {
      return 'Passwords do not match.';
    }
    return null;
  }

  Future<void> _onSubmit() async {
    final error = _validate();
    if (error != null) {
      _showSnack(error, _C.red);
      return;
    }
    
    setState(() => _isLoading = true);
    //  API call
    try {
    final response = await ApiService.instance.postAuth(
    '/paramedic/register/initiate',
    {
     "fullname": _fullNameCtrl.text,
     "badgeid": _badgeIdCtrl.text,
     "email": _emailCtrl.text,
     "phone": _phoneCtrl.text,
     "station": _stationCtrl.text,
     "shift": _shift,
     "password": _passwordCtrl.text,
     "role": "paramedic"
   },
   );
  print(response);

    setState(() {
    _isLoading = false;
    _showOtp = true;
  });
  _showSnack('Verification code sent to your email', _C.green);

  } catch (e) {
    setState(() => _isLoading = false);
    _showSnack('Email already exist', _C.red);
  }

  }

  Future<void> _onVerifyOtp() async {
    final otp = _otpCtrls.map((c) => c.text).join();
    if (otp.length < 6) {
      _showSnack('Enter the complete 6-digit code.', _C.red);
      return;
    }
    setState(() => _isLoading = true);
    try {
  await ApiService.instance.postAuth(
    '/paramedic/register/verify',
    {
      "email": _emailCtrl.text,
      "otp": otp,
    },
  );

  setState(() => _isLoading = false);
  _showSuccessSheet();

} catch (e) {
  setState(() => _isLoading = false);
  _showSnack('Invalid verification code', _C.red);
}
}
Future<void> _resendOtp() async {
  try {
    await ApiService.instance.postAuth(
      '/paramedic/register/resend-otp',
      {"email": _emailCtrl.text.trim().toLowerCase()}, 
    );
    _showSnack('Code resent successfully', _C.green);
  } catch (e) {
    _showSnack('Failed to resend code', _C.red);
  }
}
  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _C.greenBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_rounded, size: 32, color: _C.green),
            ),
            const SizedBox(height: 16),
            Text(
              'Account Verified!',
              style: TextStyle(
                color: _C.navy,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The medical staff account for ${_fullNameCtrl.text} has been created and verified successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () {
                Navigator.pop(ctx); // close sheet
                Navigator.pop(context); // go back to admin
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: _C.accent,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _C.accent.withOpacity( .38),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Return to Dashboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned.fill(child: _AnimatedBg()),
          SafeArea(
            child: Column(
              children: [
                _buildNav(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .05),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _showOtp ? _buildOtpView() : _buildFormView(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Nav ──────────────────────────────────────
  Widget _buildNav() {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _enterCtrl,
        curve: const Interval(0, .4, curve: Curves.easeOut),
      ),
      child: Container(
        height: 60,
        margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity( .95),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _C.fieldBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3A6EA5).withOpacity( .08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Back button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: _C.fieldBorder),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 15,
                  color: _C.navyMid,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: _C.accent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: _C.accent.withOpacity( .30),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'SALAMEH ADMIN',
                style: TextStyle(
                  color: _C.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: _C.fieldBorder),
                ),
                child: Text(
                  'Dashboard',
                  style: TextStyle(
                    color: _C.navyMid,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Form view ────────────────────────────────
  Widget _buildFormView() {
    return FadeTransition(
      key: const ValueKey('form'),
      opacity: CurvedAnimation(
        parent: _enterCtrl,
        curve: const Interval(.15, .65, curve: Curves.easeOut),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 22),
          // Hero header
          _buildHero(),
          const SizedBox(height: 20),
          // Form card
          _buildCard(
            icon: Icons.person_add_outlined,
            title: 'Staff Credentials & Details',
            child: Column(
              children: [
                // Full name — full width
                _field(
                  label: 'FULL NAME',
                  hint: 'e.g. Dr. Qusai Ibrahim',
                  ctrl: _fullNameCtrl,
                  focus: _fullNameFocus,
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 16),
                // Badge + Email
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field(
                        label: 'BADGE ID',
                        hint: 'DOC-2025-X',
                        ctrl: _badgeIdCtrl,
                        focus: _badgeIdFocus,
                        icon: Icons.fingerprint_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        label: 'OFFICIAL EMAIL',
                        hint: 'doctor@salameh.jo',
                        ctrl: _emailCtrl,
                        focus: _emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        icon: Icons.mail_outline_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Phone + Station
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field(
                        label: 'PHONE',
                        hint: '+962 7XXXXXXX',
                        ctrl: _phoneCtrl,
                        focus: _phoneFocus,
                        keyboardType: TextInputType.phone,
                        icon: Icons.phone_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        label: 'STATION',
                        hint: 'Main Medical Center',
                        ctrl: _stationCtrl,
                        focus: _stationFocus,
                        icon: Icons.location_on_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Shift dropdown
                _dropdown(
                  label: 'WORK SHIFT',
                  value: _shift,
                  items: ['Day Shift', 'Night Shift', 'Rotating'],
                  onChanged: (v) => setState(() => _shift = v!),
                  icon: Icons.schedule_outlined,
                ),
                const SizedBox(height: 16),
                // Passwords
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _field(
                        label: 'TEMPORARY PASSWORD',
                        hint: 'Set password',
                        ctrl: _passwordCtrl,
                        focus: _passwordFocus,
                        obscure: _obscurePass,
                        icon: Icons.lock_outline_rounded,
                        suffix: GestureDetector(
                          onTap: () =>
                              setState(() => _obscurePass = !_obscurePass),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Icon(
                              _obscurePass
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              key: ValueKey(_obscurePass),
                              size: 17,
                              color: _C.steel,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _field(
                        label: 'CONFIRM PASSWORD',
                        hint: 'Repeat password',
                        ctrl: _confirmPassCtrl,
                        focus: _confirmPassFocus,
                        obscure: _obscureConfirm,
                        icon: Icons.lock_reset_outlined,
                        suffix: GestureDetector(
                          onTap: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              key: ValueKey(_obscureConfirm),
                              size: 17,
                              color: _C.steel,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Password hint
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 13,
                        color: _C.steel,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Min 6 chars, include uppercase, number & symbol (@#\$)',
                          style: TextStyle(color: _C.steel, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Buttons
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: _C.fieldBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _C.fieldBorder),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: _C.navyMid,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: _isLoading ? null : _onSubmit,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: _C.accent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _C.accent.withOpacity( .40),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _isLoading
                          ? const SizedBox(
                              key: ValueKey('ld'),
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Row(
                              key: const ValueKey('btn'),
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.mark_email_unread_outlined,
                                  size: 17,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Send Verification Code',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── OTP view ─────────────────────────────────
  Widget _buildOtpView() {
    return Column(
      key: const ValueKey('otp'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        _buildHero(isOtp: true),
        const SizedBox(height: 20),
        _buildCard(
          icon: Icons.verified_outlined,
          title: 'Verify Email',
          child: Column(
            children: [
              // Email display
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _C.fieldBorder),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.mail_outline_rounded,
                      size: 18,
                      color: _C.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Code sent to:',
                            style: TextStyle(
                              color: _C.steel,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _emailCtrl.text,
                            style: TextStyle(
                              color: _C.navy,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              // OTP boxes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (i) => _otpBox(
                    ctrl: _otpCtrls[i],
                    focus: _otpFocus[i],
                    onChanged: (v) {
                      if (v.length == 1 && i < 5) {
                        FocusScope.of(context).requestFocus(_otpFocus[i + 1]);
                      } else if (v.isEmpty && i > 0) {
                        FocusScope.of(context).requestFocus(_otpFocus[i - 1]);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: GestureDetector(
                  onTap: _resendOtp,
                  child: Text(
                    'Resend code',
                    style: TextStyle(
                      color: _C.navyMid,
                      fontSize: 13,
                      
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationColor: _C.navyMid,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _showOtp = false;
                  for (final c in _otpCtrls) {
                    c.clear();
                  }
                }),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: _C.fieldBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _C.fieldBorder),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Back',
                    style: TextStyle(
                      color: _C.navyMid,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: _isLoading ? null : _onVerifyOtp,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: _C.accent,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _C.accent.withOpacity( .40),
                        blurRadius: 18,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _isLoading
                        ? const SizedBox(
                            key: ValueKey('ld2'),
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Row(
                            key: const ValueKey('btn2'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                size: 17,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Verify & Register',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Hero header ──────────────────────────────
  Widget _buildHero({bool isOtp = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_C.navy, _C.navyMid],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _C.navy.withOpacity( .25),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity( .15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity( .2)),
            ),
            child: Icon(
              isOtp
                  ? Icons.mark_email_read_outlined
                  : Icons.person_add_outlined,
              size: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOtp ? 'Verify Email' : 'Create Medical Account',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isOtp
                      ? 'Enter the 6-digit code sent to the staff email.'
                      : 'Register and verify a new medical professional.',
                  style: TextStyle(
                    color: Colors.white.withOpacity( .65),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Card wrapper ─────────────────────────────
  Widget _buildCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3A6EA5).withOpacity( .07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: _C.fieldBg.withOpacity( .6),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _C.accentLight,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 15, color: _C.accent),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: _C.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: _C.divider, height: 1),
          Padding(padding: const EdgeInsets.all(18), child: child),
        ],
      ),
    );
  }

  // ─── Form field ───────────────────────────────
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
      builder: (_, isFocused, __) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: isFocused ? _C.navyMid : _C.steel,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 7),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: isFocused ? Colors.white : _C.fieldBg,
              border: Border.all(
                color: isFocused ? _C.focusBorder : _C.fieldBorder,
                width: isFocused ? 1.5 : 1.0,
              ),
              boxShadow: isFocused
                  ? [
                      BoxShadow(
                        color: _C.focusBorder.withOpacity( .13),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: TextField(
              controller: ctrl,
              focusNode: focus,
              obscureText: obscure,
              keyboardType: keyboardType,
              style: TextStyle(
                fontSize: 14,
                color: _C.navy,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: _C.focusBorder,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: _C.steel.withOpacity( .45),
                  fontSize: 13,
                ),
                prefixIcon: icon != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 12, right: 8),
                        child: Icon(
                          icon,
                          size: 16,
                          color: isFocused ? _C.focusBorder : _C.steel,
                        ),
                      )
                    : null,
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                suffixIcon: suffix != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: suffix,
                      )
                    : null,
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 13,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Dropdown ─────────────────────────────────
  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: _C.steel,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14, color: _C.navy),
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: Icon(icon, size: 16, color: _C.steel),
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 13,
            ),
            filled: true,
            fillColor: _C.fieldBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.focusBorder, width: 1.5),
            ),
          ),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    e,
                    style: TextStyle(fontSize: 14, color: _C.navy),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  // ─── OTP box ──────────────────────────────────
  Widget _otpBox({
    required TextEditingController ctrl,
    required FocusNode focus,
    required ValueChanged<String> onChanged,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: _FocusNotifier(focus),
      builder: (_, isFocused, __) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: isFocused ? Colors.white : _C.fieldBg,
          border: Border.all(
            color: isFocused ? _C.accent : _C.fieldBorder,
            width: isFocused ? 1.8 : 1.0,
          ),
          boxShadow: isFocused
              ? [
                  BoxShadow(
                    color: _C.accent.withOpacity( .14),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: TextField(
          controller: ctrl,
          focusNode: focus,
          onChanged: onChanged,
          maxLength: 1,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: _C.navy,
          ),
          cursorColor: _C.accent,
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}