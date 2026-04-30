import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/auth_provider.dart';
import '../auth/login_page.dart';
import '../../shared/app_language.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'user_home_page.dart';

// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy        = Color(0xFF1A3A5C);
  static const navyMid     = Color(0xFF2D5480);
  static const steel       = Color(0xFF4A7BA8);
  static const accent      = Color(0xFFFF6A2B);
  //static const accentLight = Color(0xFFFFF0E8);
  static const fieldBg     = Color(0xFFF0F6FF);
  static const fieldBorder = Color(0xFFCCDEF5);
  static const focusBorder = Color(0xFF4A90D9);
  static const divider     = Color(0xFFE8F0FA);
  static const green       = Color(0xFF27AE60);
  //static const greenBg     = Color(0xFFF0FFF4);
  //static const greenBorder = Color(0xFFB2DFCC);
  static const red         = Color(0xFFE11D48);
  static const redBg       = Color(0xFFFFF5F5);
  static const redBorder   = Color(0xFFFEB2B2);
  //static const redDark     = Color(0xFFD32F2F);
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
          col.withOpacity(op), col.withOpacity(00),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
    blob(Offset(w*.88+math.sin(t*math.pi*2)*18, h*.08),
        w*.5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w*.08+math.cos(t*math.pi*2+1.3)*14, h*.82),
        w*.55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w*.5, h*.40+math.sin(t*math.pi*2+2)*10),
        w*.28, const Color(0xFFD4CCFF), .32);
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
    _ctrl = AnimationController(vsync: this,
        duration: const Duration(seconds: 8))..repeat();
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
            colors: [Color(0xFFEEF5FF), Color(0xFFF5F9FF),
                     Color(0xFFEDF4FF), Color(0xFFF8F6FF)],
            stops: [0, .35, .70, 1],
          ),
        ),
      ),
    ),
  );
}

// ─────────────────────────────────────────────
// Settings Page
// ─────────────────────────────────────────────
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;

  // ── Accordion state ───────────────────────────
  bool _securityExpanded = false;
  bool _dangerExpanded   = false;
  bool _langExpanded     = false;
  bool _fastLoginExpanded = false;

  String _currentAuthMethod = 'none';

  // ── Password fields ───────────────────────────
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl     = TextEditingController();
  final _confirmCtrl     = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew     = true;
  bool _obscureConfirm = true;
  bool _isSavingPass   = false;

  // ── Delete password field ─────────────────────
  final _deletePassCtrl = TextEditingController();
  bool _obscureDelete  = true;

  @override
  void initState() {
    super.initState();
    _loadAuthMethod();
    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800))..forward();
  }

  Future<void> _loadAuthMethod() async {
  final prefs = await SharedPreferences.getInstance();
  setState(() {
    _currentAuthMethod = prefs.getString('auth_method') ?? 'none';
  });
}

  @override
  void dispose() {
    _enterCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    _deletePassCtrl.dispose();
    super.dispose();
  }

  // ── Password validation ───────────────────────
  Future<void> _changePassword() async {
  final p1 = _newPassCtrl.text;
  final p2 = _confirmCtrl.text;
  final regex = RegExp(r'^(?=.*[A-Z])(?=.*\d)(?=.*[@#$])[A-Za-z\d@#$]{6,}$');

  // 1. التحقق من التطابق
  if (p1 != p2) {
    _snack(context.s.passwordMismatch, _C.red); 
    return;
  }

  // 2. التحقق من القوة
  if (!regex.hasMatch(p1)) {
    _snack(context.s.passWeak, _C.red); 
    return;
  }

  // 3. التحقق من كلمة السر الحالية
  if (_currentPassCtrl.text.isEmpty) {
    _snack(context.s.enterCurrentPass, _C.red); 
    return;
  }

  setState(() => _isSavingPass = true);

  try {
    // نداء الـ API الحقيقي من الـ Provider
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final error = await auth.changePassword(
      _currentPassCtrl.text, 
      p1
    );

    if (!mounted) return;
    setState(() => _isSavingPass = false);

    if (error == null) {
      // نجاح وتصفير الحقول
      _snack(context.s.passUpdated, _C.green);
      _currentPassCtrl.clear(); 
      _newPassCtrl.clear(); 
      _confirmCtrl.clear();
      setState(() => _securityExpanded = false);
    } else {
      // عرض خطأ السيرفر باللون الأحمر
      _snack(error, _C.red);
    }
  } catch (e) {
    if (mounted) {
      setState(() => _isSavingPass = false);
      _snack("Connection error", _C.red);
    }
  }
}

  void _disableAccount() {
    _deletePassCtrl.clear(); 

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, 
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(color: _C.fieldBorder, borderRadius: BorderRadius.circular(2))),
            Container(width: 56, height: 56,
              decoration: BoxDecoration(color: _C.fieldBg, shape: BoxShape.circle),
              child: Icon(Icons.pause_circle_outline_rounded, size: 28, color: _C.navyMid)),
            const SizedBox(height: 14),
            Text(context.s.deactivateTitle, style: TextStyle(color: _C.navy, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(context.s.deactivateBody, textAlign: TextAlign.center, style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
            const SizedBox(height: 20),
            
            // إضافة حقل الباسورد (هذا ما كان ينقصك)
            _passField(
              label: context.s.settingsConfirmPass,
              ctrl: _deletePassCtrl,
              obscure: _obscureDelete,
              onToggle: () => setModalState(() => _obscureDelete = !_obscureDelete), // استخدام setModalState
                icon: Icons.lock_outline_rounded,
            ),
            const SizedBox(height: 20),

            Row(children: [
              Expanded(child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(height: 50, alignment: Alignment.center,
                  decoration: BoxDecoration(color: _C.fieldBg, borderRadius: BorderRadius.circular(14)),
                  child: Text(context.isArabic ? 'إلغاء' : 'Cancel', style: TextStyle(color: _C.navyMid, fontWeight: FontWeight.w600))))),
              const SizedBox(width: 12),
              Expanded(child: GestureDetector(
                onTap: () async {
                  if (_deletePassCtrl.text.isEmpty) {
                    _snack(context.s.enterPassToConfirm, _C.red); return;
                  }
                  
                  // تنفيذ التعطيل الفعلي في السيرفر
                  final error = await context.read<AuthProvider>().disableAccount(_deletePassCtrl.text);
                  
                  if (error == null) {
                    Navigator.pop(ctx);
                    Navigator.pushAndRemoveUntil(
                      context, MaterialPageRoute(builder: (context) => const LoginPage()), (route) => false);
                  } else {
                    _snack(error, _C.red); // عرض الخطأ لو الباسورد غلط مثلاً
                  }
                },
                child: Container(height: 50, alignment: Alignment.center,
                  decoration: BoxDecoration(color: _C.navy, borderRadius: BorderRadius.circular(14)),
                  child: Text(context.s.deactivateConfirm, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))))),
            ]),
            const SizedBox(height: 8),
          ]),
        ),
      ),
      ),
    );
  }

  // ── Delete account ────────────────────────────
  void _deleteAccount() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder( 
        builder: (context, setModalState) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: _C.fieldBorder,
                borderRadius: BorderRadius.circular(2))),
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(color: _C.redBg, shape: BoxShape.circle),
              child: Icon(Icons.delete_forever_rounded, size: 28, color: _C.red)),
            const SizedBox(height: 14),
            Text(context.s.wipeTitle, style: TextStyle(
                color: _C.navy, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              context.s.wipeBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
            const SizedBox(height: 20),
            // Password field
            _passField(
              label: context.s.settingsConfirmPass,
              ctrl: _deletePassCtrl,
              obscure: _obscureDelete,
              onToggle: () => setModalState(() => _obscureDelete = !_obscureDelete), 
                icon: Icons.lock_outline_rounded,
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: GestureDetector(
                onTap: () { Navigator.pop(ctx); _deletePassCtrl.clear(); },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: _C.fieldBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _C.fieldBorder)),
                  alignment: Alignment.center,
                  child: Text(context.s.cancel, style: TextStyle(
                      color: _C.navyMid, fontWeight: FontWeight.w600))))),
              const SizedBox(width: 12),
              Expanded(child: GestureDetector(
                onTap: () async { // أضف async هنا
                  if (_deletePassCtrl.text.isEmpty) {
                    _snack(context.s.enterPassToConfirm, _C.red); return;
                  }
                  
                  // 1. استدعاء دالة الحذف الفعلية من الـ Provider
                  final error = await context.read<AuthProvider>().deleteAccount(_deletePassCtrl.text);
                  
                  if (!mounted) return;

                  if (error == null) {
                    // 2. نجاح الحذف: نغلق النافذة وننظف الحقل ونخرج للوجن
                    Navigator.pop(ctx);
                    _deletePassCtrl.clear();
                    
                    Navigator.pushAndRemoveUntil(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (context, animation, secondaryAnimation) => const LoginPage(),
                        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                            FadeTransition(opacity: animation, child: child),
                        transitionDuration: const Duration(milliseconds: 350),
                      ),
                      (route) => false,
                    );
                  } else {
                    // 3. فشل الحذف: نعرض رسالة الخطأ (مثلاً كلمة السر خاطئة)
                    _snack(error, _C.red);
                  }
                },
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: _C.red,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(
                      color: _C.red.withOpacity(0.30),
                      blurRadius: 12, offset: const Offset(0, 4))]),
                  alignment: Alignment.center,
                  child: Text(context.s.wipeBtn, style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700))),
              )),
              ]),
            const SizedBox(height: 8),
          ]),
        ),
      ),
      ),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ));
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isAr = context.isArabic;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(
          child: Column(children: [
            _buildNav(),
            Expanded(child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 40),
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _enterCtrl,
                    curve: const Interval(.1, .7, curve: Curves.easeOut)),
                child: Column(children: [
                  // ── Language card ──────────────
                  _accordionCard(
                    icon: Icons.language_rounded,
                    iconColor: _C.accent,
                    title: context.s.languageTitle,
                    expanded: _langExpanded,
                    onTap: () => setState(
                        () => _langExpanded = !_langExpanded),
                    child: _buildLanguageSection(isAr),
                  ),
                  const SizedBox(height: 12),

                  _accordionCard(
                    icon: Icons.fingerprint_rounded,
                    iconColor: _C.accent,
                    title: "الدخول السريع",
                    expanded: _fastLoginExpanded, // عرف متغير bool في الأعلى لهذا القسم
                    onTap: () => setState(() => _fastLoginExpanded = !_fastLoginExpanded),
                    child: _buildFastLoginSection(),
                  ),

                  // ── Security card ──────────────
                  _accordionCard(
                    icon: Icons.shield_outlined,
                    iconColor: _C.accent,
                    title: context.s.securityTitle,
                    expanded: _securityExpanded,
                    onTap: () => setState(
                        () => _securityExpanded = !_securityExpanded),
                    child: _buildPasswordSection(),
                  ),
                  const SizedBox(height: 12),

                  // ── Danger zone card ───────────
                  _accordionCard(
                    icon: Icons.warning_amber_rounded,
                    iconColor: _C.red,
                    title: context.s.dangerZoneTitle,
                    titleColor: _C.red,
                    expanded: _dangerExpanded,
                    onTap: () => setState(
                        () => _dangerExpanded = !_dangerExpanded),
                    child: _buildDangerSection(),
                  ),

                  const SizedBox(height: 32),
                  // Footer
                  Text(
                    '© ${DateTime.now().year} ${context.s.salamehFooter}',
                    style: TextStyle(color: _C.steel, fontSize: 11),
                    textAlign: TextAlign.center),
                ]),
              ),
            )),
          ]),
        ),
      ]),
    );
  }

  // ─── Nav ──────────────────────────────────────
  Widget _buildNav() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(0.08),
          blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const HomePage(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) =>
                      FadeTransition(opacity: animation, child: child),
              transitionDuration: const Duration(milliseconds: 350),
            ),
            (route) => false,
          ),
          child: Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.fieldBorder)),
            child: Icon(Icons.arrow_back_ios_new_rounded,
                size: 14, color: _C.navyMid),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity(0.30),
              blurRadius: 8, offset: const Offset(0, 3))]),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(context.s.settingsTitle, style: TextStyle(
            color: _C.navy, fontWeight: FontWeight.w800, fontSize: 15))),
        Icon(Icons.settings_outlined, size: 18, color: _C.steel),
      ]),
    );
  }

  Widget _buildFastLoginSection() {
  final auth = context.read<AuthProvider>();
  return Column(children: [
    _authOptionTile(
      title: "بصمة الوجه / الإصبع",
      icon: Icons.face_outlined,
      isActive: _currentAuthMethod == 'biometric',
      onChanged: (val) {
        if (val) {
          _showPasswordConfirmDialog(context, 'biometric');
        } else {
          _disableAuth();
        }
      },
    ),
    const Divider(color: _C.divider),
    _authOptionTile(
      title: "الرمز السري (PIN)",
      icon: Icons.grid_view_rounded,
      isActive: _currentAuthMethod == 'pin',
      onChanged: (val) {
        if (val) {
          _showPasswordConfirmDialog(context, 'pin');
        } else {
          _disableAuth();
        }
      },
    ),
  ]);
}

Widget _authOptionTile({required String title, required IconData icon, required bool isActive, required Function(bool) onChanged}) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: _C.navyMid),
    title: Text(title, style: TextStyle(color: _C.navy, fontSize: 14, fontWeight: FontWeight.w600)),
    trailing: Switch(
      value: isActive,
      activeColor: _C.accent,
      onChanged: onChanged,
    ),
  );
}

  void _showPasswordConfirmDialog(BuildContext context, String method) {
  final passCtrl = TextEditingController();
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("تأكيد الهوية"),
      content: TextField(
        controller: passCtrl,
        obscureText: true,
        decoration: const InputDecoration(hintText: "أدخل كلمة سر الحساب للتفعيل"),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("إلغاء")),
        ElevatedButton(
          onPressed: () async {
            final email = context.read<AuthProvider>().session!.email;

            if (method == 'biometric') {
              await context.read<AuthProvider>().enableBiometrics(email, passCtrl.text);
              Navigator.pop(ctx); // إغلاق ديالوج الباسورد
              _loadAuthMethod();
            } else {
             Navigator.pop(ctx); 
              _showSetupPinDialog(context, email, passCtrl.text);
            }
          },
          child: const Text("تأكيد"),
        ),
      ],
    ),
  );
}

// دالة لإلغاء التفعيل تماماً
Future<void> _disableAuth() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('auth_method', 'none');
  // ممكن تنظف الـ Secure Storage هون إذا بدك زيادة أمان
  _loadAuthMethod();
}

  // ─── Language section ─────────────────────────
  Widget _buildLanguageSection(bool isAr) {
    return Column(children: [
      Text(
        context.s.languageSubtitle,
        style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: _langChip('English', 'EN', !isAr, () {
          if (isAr) context.toggleLanguage();
        })),
        const SizedBox(width: 12),
        Expanded(child: _langChip('العربية', 'AR', isAr, () {
          if (!isAr) context.toggleLanguage();
        })),
      ]),
    ]);
  }

  Widget _langChip(String label, String code, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: active ? _C.accent : _C.fieldBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? _C.accent : _C.fieldBorder,
            width: active ? 2 : 1),
          boxShadow: active ? [BoxShadow(
            color: _C.accent.withOpacity(0.30),
            blurRadius: 12, offset: const Offset(0, 5))] : [],
        ),
        child: Column(children: [
          Text(code, style: TextStyle(
              color: active ? Colors.white : _C.steel,
              fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(
              color: active ? Colors.white.withOpacity(0.85) : _C.navyMid,
              fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  // ─── Password section ─────────────────────────
  Widget _buildPasswordSection() {
    return Column(children: [
      _passField(
        label: context.s.currentPassword,
        ctrl: _currentPassCtrl,
        obscure: _obscureCurrent,
        onToggle: () => setState(() => _obscureCurrent = !_obscureCurrent),
        icon: Icons.lock_outline_rounded,
      ),
      const SizedBox(height: 12),
      _passField(
        label: context.s.settingsNewPassword,
        ctrl: _newPassCtrl,
        obscure: _obscureNew,
        onToggle: () => setState(() => _obscureNew = !_obscureNew),
        icon: Icons.lock_reset_outlined,
        hint: context.s.passwordHintReq,
      ),
      const SizedBox(height: 12),
      _passField(
        label: context.s.confirmNewPassword,
        ctrl: _confirmCtrl,
        obscure: _obscureConfirm,
        onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
        icon: Icons.lock_rounded,
      ),
      const SizedBox(height: 8),
      // Hint
      Row(children: [
        Icon(Icons.info_outline_rounded, size: 12, color: _C.steel),
        const SizedBox(width: 6),
        Expanded(child: Text(
          context.s.passwordHintSecurity,
          style: TextStyle(color: _C.steel, fontSize: 11))),
      ]),
      const SizedBox(height: 16),
      GestureDetector(
        onTap: _isSavingPass ? null : _changePassword,
        child: Container(
          width: double.infinity, height: 50,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity(0.35),
              blurRadius: 14, offset: const Offset(0, 5))]),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _isSavingPass
                ? const SizedBox(key: ValueKey('ld'),
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white)))
                : Row(key: const ValueKey('btn'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    const Icon(Icons.security_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(context.s.updateSecurity,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ]),
          ),
        ),
      ),
    ]);
  }

  Widget _passField({
    required String label,
    required TextEditingController ctrl,
    required bool obscure,
    required VoidCallback onToggle,
    required IconData icon,
    String? hint,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: _C.fieldBg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _C.fieldBorder)),
        child: TextField(
          controller: ctrl,
          obscureText: obscure,
          style: TextStyle(fontSize: 14, color: _C.navy,
              fontWeight: FontWeight.w500),
          cursorColor: _C.focusBorder,
          decoration: InputDecoration(
            hintText: hint ?? '••••••••',
            hintStyle: TextStyle(
                color: _C.steel.withOpacity(0.45), fontSize: 13),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Icon(icon, size: 16, color: _C.steel)),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: GestureDetector(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Icon(
                  obscure ? Icons.visibility_off_outlined
                           : Icons.visibility_outlined,
                  size: 17, color: _C.steel))),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 13),
            border: InputBorder.none,
          ),
        ),
      ),
    ]);
  }

  // ─── Danger section ───────────────────────────
  Widget _buildDangerSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _C.redBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _C.redBorder)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.warning_rounded, size: 15, color: _C.red),
          const SizedBox(width: 8),
          Expanded(child: Text(
            context.s.dangerWarning,
            style: TextStyle(color: _C.red, fontSize: 12, height: 1.5))),
        ]),
      ),
      const SizedBox(height: 14),
      // Deactivate
      GestureDetector(
        onTap: _disableAccount,
        child: Container(
          width: double.infinity, height: 50,
          decoration: BoxDecoration(
            color: _C.fieldBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _C.navy.withOpacity(0.30))),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.pause_circle_outline_rounded,
                size: 18, color: _C.navyMid),
            const SizedBox(width: 8),
            Text(context.s.deactivateBtn,
                style: TextStyle(color: _C.navyMid,
                    fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      // Delete
      GestureDetector(
        onTap: _deleteAccount,
        child: Container(
          width: double.infinity, height: 50,
          decoration: BoxDecoration(
            color: _C.red,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(
              color: _C.red.withOpacity(0.30),
              blurRadius: 12, offset: const Offset(0, 4))]),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.delete_forever_rounded,
                size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(context.s.deleteBtn,
                style: const TextStyle(color: Colors.white,
                    fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    ]);
  }

  // ─── Accordion card ───────────────────────────
  Widget _accordionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    Color? titleColor,
    required bool expanded,
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(0.07),
          blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Column(children: [
        // Header — always visible
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: expanded
                  ? const BorderRadius.vertical(top: Radius.circular(20))
                  : BorderRadius.circular(20)),
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: TextStyle(
                  color: titleColor ?? _C.navy,
                  fontSize: 15, fontWeight: FontWeight.w700))),
              AnimatedRotation(
                duration: const Duration(milliseconds: 250),
                turns: expanded ? .5 : 0,
                child: Icon(Icons.keyboard_arrow_down_rounded,
                    size: 22, color: _C.steel),
              ),
            ]),
          ),
        ),
        // Expandable body
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 300),
          crossFadeState: expanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: Column(children: [
            Divider(color: _C.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(18),
              child: child),
          ]),
        ),
      ]),
    );
  }

  // ─── Confirm bottom sheet ─────────────────────
  Widget _confirmSheet({
    required BuildContext ctx,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String body,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onConfirm,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
          margin: const EdgeInsets.only(bottom: 18),
          decoration: BoxDecoration(
            color: _C.fieldBorder,
            borderRadius: BorderRadius.circular(2))),
        Container(width: 56, height: 56,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 28, color: iconColor)),
        const SizedBox(height: 14),
        Text(title, style: TextStyle(
            color: _C.navy, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(body, textAlign: TextAlign.center,
            style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(child: GestureDetector(
            onTap: () => Navigator.pop(ctx),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: _C.fieldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _C.fieldBorder)),
              alignment: Alignment.center,
              child: Text(context.isArabic ? 'إلغاء' : 'Cancel', style: TextStyle(
                  color: _C.navyMid, fontWeight: FontWeight.w600))))),
          const SizedBox(width: 12),
          Expanded(child: GestureDetector(
            onTap: onConfirm,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: confirmColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                  color: confirmColor.withOpacity(0.30),
                  blurRadius: 12, offset: const Offset(0, 4))]),
              alignment: Alignment.center,
              child: Text(confirmLabel, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w700))))),
        ]),
        const SizedBox(height: 8),
      ]),
    );
  }

  // أضف هذه الدالة في نهاية كلاس _SettingsPageState
void _showSetupPinDialog(BuildContext context, String email, String pass) {
  final List<TextEditingController> ctrls = List.generate(4, (_) => TextEditingController());
  final List<FocusNode> nodes = List.generate(4, (_) => FocusNode());

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text("ضبط الرمز السري الجديد", textAlign: TextAlign.center),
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
                if (mounted) {
                  Navigator.pop(ctx);
                  _loadAuthMethod(); // تحديث الواجهة لتظهر أن الـ PIN مفعل
                  _snack("تم تفعيل الرمز السري بنجاح!", const Color(0xFF27AE60));
                }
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