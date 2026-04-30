import 'package:flutter/material.dart';
import '../../../core/api_service.dart';
import '../../../core/auth_provider.dart';
import 'add_child_page.dart';
import '../profile/view_edit_user_page.dart';
import '../../../shared/app_language.dart';

import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math' as math;

// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy        = Color(0xFF1A3A5C);
  static const navyMid     = Color(0xFF2D5480);
  static const steel       = Color(0xFF4A7BA8);
  static const accent      = Color(0xFFFF6A2B);
  // static const accentLight = Color(0xFFFFF0E8);
  static const fieldBg     = Color(0xFFF0F6FF);
  static const fieldBorder = Color(0xFFCCDEF5);
  static const divider     = Color(0xFFE8F0FA);
  // static const green       = Color(0xFF27AE60);
  // static const greenBg     = Color(0xFFF0FFF4);
  static const red         = Color(0xFFE53E3E);
  static const redBg       = Color(0xFFFFF5F5);
  static const redBorder   = Color(0xFFFEB2B2);
  // static const purple      = Color(0xFF6B46C1);
  // static const purpleLight = Color(0xFFF5F0FF);
  // static const purpleBorder= Color(0xFFD6BCFA);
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
class _AnimatedBgState extends State<_AnimatedBg>
    with SingleTickerProviderStateMixin {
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
// View Child Page
// ─────────────────────────────────────────────
class ViewChildPage extends StatefulWidget {
  const ViewChildPage({super.key});
  @override
  State<ViewChildPage> createState() => _ViewChildPageState();
}

class _ViewChildPageState extends State<ViewChildPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;
  bool _loading = true;
  List<Map<String, dynamic>> _children = [];

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800))..forward();
    _fetchChildren();
  }

  @override
  void dispose() { _enterCtrl.dispose(); super.dispose(); }

  // ── Fetch from API ─────────────────────────────────────────────────────────
  Future<void> _fetchChildren() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/user/children');
      setState(() {
        _children = List<Map<String, dynamic>>.from(res['data'] ?? []);
        _loading  = false;
      });
      // تحديث عدد الأطفال في الـ session
      if (mounted) {
        context.read<AuthProvider>().updateSession(childrenCount: _children.length);
      }
    } on ApiException catch (e) {
      setState(() => _loading = false);
      _snack(e.message, _C.red);
    }
  }

  String _age(String? dob) {
    if (dob == null || dob.isEmpty) return '';
    try {
      final b = DateTime.parse(dob);
      final t = DateTime.now();
      int age = t.year - b.year;
      if (t.month < b.month || (t.month == b.month && t.day < b.day)) age--;
      return '$age yrs';
    } catch (_) { return ''; }
  }

  void _goToEdit(Map<String, dynamic> c) async {
    final result = await Navigator.push(context, PageRouteBuilder(
      pageBuilder: (context, animation, _) => ViewEditUserPage(
        isChild: true,
        initialData: ProfileData(
          childId: c['childid'],
          imageUrl: c['imageurl'],
          name: c['fullname'] ?? '',
          nationalId: c['nationalityid'] ?? '',
          bloodType: c['bloodtype'] ?? '',
          allergies: c['allergies'] ?? '',
          birthdate: c['birthdate'] ?? '',
          gender: c['gender'] ?? '',
          nationality: c['nationality'] ?? '',
          chronicDiseases: c['chronicdiseases'] ?? '',
          emergencyContact: c['emergencyphone'] ?? '',
          address: c['address'] ?? '',
          notes: c['notes'] ?? '',
          malignantHistory: c['malignanthistory'] ?? '',
          isIdLocked: true,
        ),
      ),
      transitionsBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: child),
      transitionDuration: const Duration(milliseconds: 380),
    ));

    // لو رجع true يعني تم حذف الطفل — نحدّث القائمة
    if (result == true) _fetchChildren();
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Widget _buildAvatar(String? imageUrl, String name, {double size = 50}) {

  if (imageUrl == null || imageUrl.isEmpty) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: _C.accent.withOpacity(.1),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(color: _C.accent, fontWeight: FontWeight.bold, fontSize: size * 0.4),
      ),
    );
  }

  return CachedNetworkImage(
    key: ValueKey(imageUrl),
    imageUrl: ApiService.instance.getOptimizedImageUrl(
    imageUrl, 
    width: size.toInt()
  ),
    imageBuilder: (context, imageProvider) => Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
      ),
    ),
    placeholder: (context, url) => SizedBox(width: size, height: size, child: const CircularProgressIndicator(strokeWidth: 2)),
    errorWidget: (context, url, error) => _buildAvatar(null, name, size: size),
  );
}

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(child: Column(children: [
          _buildNav(),
          Expanded(child: _loading
              ? _buildLoading()
              : _children.isEmpty
                  ? _buildEmpty()
                  : RefreshIndicator(
                      onRefresh: _fetchChildren,
                      color: _C.accent,
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
                        itemCount: _children.length,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: FadeTransition(
                            opacity: CurvedAnimation(parent: _enterCtrl,
                                curve: Interval(
                                  (i * 0.15).clamp(0.0, 0.8),
                                  ((i * 0.15) + 0.4).clamp(0.0, 1.0),
                                  curve: Curves.easeOut)),
                            child: _buildChildCard(_children[i]),
                          ),
                        ),
                      ),
                    )),
        ])),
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
              boxShadow: [BoxShadow(color: _C.accent.withOpacity(.30),
                  blurRadius: 8, offset: const Offset(0, 3))]),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.w900, fontSize: 17))),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.s.childrenProfiles, style: TextStyle(color: _C.navy,
                fontWeight: FontWeight.w800, fontSize: 14)),
            Text('${_children.length} ${context.s.dependentsLabel}${_children.length != 1 ? 's' : ''}',
                style: TextStyle(color: _C.steel, fontSize: 11)),
          ],
        )),
        GestureDetector(
          onTap: () async {
            final added = await Navigator.push(context, PageRouteBuilder(
              pageBuilder: (context, animation, _) => const AddChildPage(),
              transitionsBuilder: (context, animation, _, child) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                    .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                child: child),
              transitionDuration: const Duration(milliseconds: 380),
            ));
            if (added == true) _fetchChildren();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _C.accent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: _C.accent.withOpacity(.30),
                  blurRadius: 8, offset: const Offset(0, 3))]),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.add_rounded, size: 15, color: Colors.white),
              SizedBox(width: 4),
              Text('Add', style: TextStyle(color: Colors.white,
                  fontSize: 12, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      ]),
    );
  }

  // ── Child card ─────────────────────────────────────────────────────────────
  Widget _buildChildCard(Map<String, dynamic> c) {
    final age       = _age(c['birthdate']);
    final name      = c['fullname'] ?? '';
    final blood     = c['bloodtype'];
    final allergy   = c['allergies'] ?? '';
    final hasAllergy= allergy.isNotEmpty && allergy.toLowerCase() != 'none';
    final hasFace   = c['has_face'] == true;
    final imageUrl  = c['imageurl'];

    return GestureDetector(
      onTap: () => _goToEdit(c),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.93),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hasAllergy ? _C.redBorder : _C.fieldBorder),
          boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.07),
              blurRadius: 14, offset: const Offset(0, 5))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            // Avatar or photo
            _buildAvatar(imageUrl, name, size: 60),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(color: _C.navy, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('ID: ${c['nationalityid'] ?? ''}', style: TextStyle(color: _C.steel, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, children: [
                if (age.isNotEmpty) _chip(Icons.cake_outlined, age),
                if ((c['gender'] ?? '').isNotEmpty) _chip(Icons.person_outline_rounded, c['gender']),
                if (!hasFace)
                  _chip(Icons.face_retouching_off_outlined, 'No Face ID', color: _C.red),
              ]),
            ])),
            if (blood != null && blood.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: _C.redBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _C.redBorder)),
                child: Column(children: [
                  Icon(Icons.bloodtype_outlined, size: 13, color: _C.red),
                  const SizedBox(height: 3),
                  Text(blood, style: TextStyle(color: _C.red, fontSize: 13,
                      fontWeight: FontWeight.w900)),
                ]),
              ),
          ]),
          if (hasAllergy) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: _C.redBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _C.redBorder)),
              child: Row(children: [
                Icon(Icons.warning_amber_rounded, size: 14, color: _C.red),
                const SizedBox(width: 7),
                Expanded(child: Text('⚠️ ALLERGY: $allergy',
                    style: TextStyle(color: _C.red, fontSize: 12, fontWeight: FontWeight.w700))),
              ]),
            ),
          ],
          const SizedBox(height: 14),
          Divider(color: _C.divider, height: 1),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _actionBtn(
              icon: Icons.manage_accounts_outlined, label: 'View Profile',
              bg: _C.accent, fg: Colors.white, shadow: true,
              onTap: () => _goToEdit(c),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color != null ? color.withOpacity(.08) : _C.fieldBg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color != null ? color.withOpacity(.3) : _C.fieldBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color ?? _C.steel),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color ?? _C.navyMid,
            fontSize: 11, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _actionBtn({required IconData icon, required String label,
      required Color bg, required Color fg, required bool shadow,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(13),
          border: shadow ? null : Border.all(color: _C.fieldBorder),
          boxShadow: shadow ? [BoxShadow(color: bg.withOpacity(.35),
              blurRadius: 12, offset: const Offset(0, 5))] : [],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 7),
          Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.93),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _C.fieldBorder),
            boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.08),
                blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 80, height: 80,
              decoration: BoxDecoration(color: _C.fieldBg, shape: BoxShape.circle,
                  border: Border.all(color: _C.fieldBorder, width: 2)),
              child: Icon(Icons.child_care_rounded, size: 38,
                  color: _C.steel.withOpacity(.50))),
            const SizedBox(height: 20),
            Text(context.s.t('No Dependents Found', 'لا يوجد أطفال مسجلون'), style: TextStyle(color: _C.navy,
                fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Text('Start by adding your family members to secure their medical access.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5)),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: () async {
                final added = await Navigator.push(context, PageRouteBuilder(
                  pageBuilder: (context, animation, _) => const AddChildPage(),
                  transitionsBuilder: (context, animation, _, child) => SlideTransition(
                    position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                        .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                    child: child),
                  transitionDuration: const Duration(milliseconds: 380),
                ));
                if (added == true) _fetchChildren();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                decoration: BoxDecoration(color: _C.accent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(color: _C.accent.withOpacity(.38),
                        blurRadius: 14, offset: const Offset(0, 5))]),
                child: const Text('+ Add First Dependent',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(_C.accent)),
      const SizedBox(height: 16),
      Text('Loading family profiles...',
          style: TextStyle(color: _C.navyMid, fontSize: 14, fontWeight: FontWeight.w600)),
    ]));
  }
}