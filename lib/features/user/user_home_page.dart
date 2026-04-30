import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../../core/auth_provider.dart';
import '../auth/login_page.dart';
import 'children/add_child_page.dart';
import 'children/view_child_page.dart';
import 'profile/face_id_page.dart';
import 'profile/view_edit_user_page.dart';
import 'settings_page.dart';
import '../../shared/app_language.dart';

import 'package:provider/provider.dart';

import 'dart:math' as math;
// 1. إضافة مكتبة الصور (تأكد من إضافتها في pubspec.yaml)
import 'package:cached_network_image/cached_network_image.dart';

// ─────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────
class _C {
  static const navy         = Color(0xFF1A3A5C);
  static const navyMid      = Color(0xFF2D5480);
  static const steel        = Color(0xFF4A7BA8);
  static const accent       = Color(0xFFFF6A2B);
  static const fieldBg      = Color(0xFFF0F6FF);
  static const fieldBorder  = Color(0xFFCCDEF5);
  static const divider      = Color(0xFFE0ECFA);
  static const purple       = Color(0xFF6B46C1);
  static const purpleLight  = Color(0xFFFDFAFF);
  static const purpleBorder = Color(0xFFF0E6FF);
}

// ─────────────────────────────────────────────
// Background — isolated widget
// ─────────────────────────────────────────────
class _AnimatedBackground extends StatefulWidget {
  const _AnimatedBackground();
  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => CustomPaint(
        painter: _BgPainter(_ctrl.value),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [
                Color(0xFFEEF5FF), Color(0xFFF5F9FF),
                Color(0xFFEDF4FF), Color(0xFFF8F6FF),
              ],
              stops: [0, .35, .70, 1],
            ),
          ),
        ),
      ),
    );
  }
}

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
    blob(Offset(w * .88 + math.sin(t * math.pi * 2) * 18,
                h * .08 + math.cos(t * math.pi * 2) * 12),
        w * .5,  const Color(0xFFFFD4B8), .58);
    blob(Offset(w * .08 + math.cos(t * math.pi * 2 + 1.3) * 14,
                h * .82 + math.sin(t * math.pi * 2 + 1.3) * 16),
        w * .55, const Color(0xFFB8D8FF), .52);
    blob(Offset(w * .15 + math.sin(t * math.pi * 2 + 2.1) * 10,
                h * .38 + math.cos(t * math.pi * 2 + 2.1) * 12),
        w * .28, const Color(0xFFD4CCFF), .36);
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
// Home Page
// ─────────────────────────────────────────────
class HomePage extends StatefulWidget {
  final String userName;
  final String userEmail;
  final int childrenCount;

  const HomePage({
    super.key,
    this.userName      = 'User',
    this.userEmail     = 'user@example.com',
    this.childrenCount = 0,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _drawerCtrl;
  late final Animation<double>   _drawerFade;
  late final Animation<Offset>   _drawerSlide;
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _drawerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _drawerFade = CurvedAnimation(
        parent: _drawerCtrl,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn);
    _drawerSlide = Tween<Offset>(
            begin: const Offset(0, -0.06), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _drawerCtrl, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() { _drawerCtrl.dispose(); super.dispose(); }

  void _openMenu()  { setState(() => _menuOpen = true);  _drawerCtrl.forward(); }
  void _closeMenu() {
    _drawerCtrl.reverse().then((_) {
      if (mounted) setState(() => _menuOpen = false);
    });
  }
  void _toggleMenu() => _menuOpen ? _closeMenu() : _openMenu();

  // 2. دالة مساعدة لعرض الصورة الشخصية أو الحرف الأول
  Widget _buildAvatar(String? imageUrl, String name, {double size = 36}) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: size, height: size,
        decoration: BoxDecoration(color: _C.accent, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: size * 0.45),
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

  // ── Navigation helper ──────────────────────────────────────────────────────
  void _navigateTo(Widget page) {
    if (_menuOpen) _closeMenu();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, _) => page,
        transitionsBuilder: (context, animation, _, child) => SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final session        = context.watch<AuthProvider>().session;
    final currentName    = session?.name  ?? widget.userName;
    final currentEmail   = session?.email ?? widget.userEmail;
    final currentCount   = session?.childrenCount ?? widget.childrenCount;
    final currentImage   = session?.imageUrl;

    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBackground()),

        SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildNav(currentName, currentEmail, currentImage, currentCount)),
              SliverToBoxAdapter(child: _buildHero(currentName)),
              SliverToBoxAdapter(child: _buildFeatureCards(currentCount)),
              SliverToBoxAdapter(child: _buildSummary(currentName, currentEmail, currentCount, currentImage)),
              SliverToBoxAdapter(child: _buildFooter()),
            ],
          ),
        ),

        // Dim overlay
        SafeArea(
          child: AnimatedBuilder(
            animation: _drawerFade,
            builder: (context, child) => IgnorePointer(
              ignoring: !_menuOpen,
              child: GestureDetector(
                onTap: _closeMenu,
                child: Container(
                    color: Colors.black.withOpacity(.18 * _drawerFade.value)),
              ),
            ),
          ),
        ),

        // Drawer
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 74, right: 16),
              child: AnimatedBuilder(
                animation: _drawerCtrl,
                builder: (ctx, child) => IgnorePointer(
                  ignoring: !_menuOpen,
                  child: FadeTransition(
                    opacity: _drawerFade,
                    child: SlideTransition(position: _drawerSlide, child: child),
                  ),
                ),
                child: _buildDrawer(currentName, currentEmail, currentImage),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // ── Nav bar ────────────────────────────────────────────────────────────────
  Widget _buildNav(String name, String email, String? imageUrl, int count) {
    return Container(
      height: 64,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(.08),
          blurRadius: 18, offset: const Offset(0, 5))],
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: _C.accent, borderRadius: BorderRadius.circular(11),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity(.32),
              blurRadius: 12, offset: const Offset(0, 4))]),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.s.appName, 
                style: const TextStyle(color: _C.navy, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.5)),
            Text(context.s.childrenRegistered(count), 
                style: const TextStyle(color: _C.steel, fontSize: 10, fontWeight: FontWeight.w500)),
          ],
        )),

        // ── Language toggle ────────────────────────────────────────────────
        GestureDetector(
          onTap: () => context.read<LanguageNotifier>().toggle(),
          child: Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.fieldBorder),
            ),
            child: Text(
              context.isArabic ? 'EN' : 'AR',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _C.navyMid),
            ),
          ),
        ),

        GestureDetector(
          onTap: _toggleMenu,
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: _menuOpen ? _C.fieldBg : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _C.fieldBorder),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (_) => Container(
                width: 16, height: 2,
                margin: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                    color: _C.navyMid,
                    borderRadius: BorderRadius.circular(2)),
              )),
            ),
          ),
        ),
      ]),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────────────────────
  Widget _buildDrawer(String name, String email, String? imageUrl) {
    final s = context.s;
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 265,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _C.fieldBorder),
          boxShadow: [BoxShadow(
            color: const Color(0xFF1A3A5C).withOpacity(.15),
            blurRadius: 36, offset: const Offset(0, 10))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [

          // User chip
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _C.fieldBorder),
            ),
            child: Row(children: [
              _buildAvatar(imageUrl, name, size: 38),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: TextStyle(color: _C.navy,
                      fontWeight: FontWeight.w700, fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                  Text(email, style: TextStyle(color: _C.steel, fontSize: 11),
                      overflow: TextOverflow.ellipsis),
                ],
              )),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Menu items ────────────────────────────────────────────────────
          _dItem(Icons.person_outline_rounded,  context.s.myInformation,
              onTap: () => _navigateTo(const ViewEditUserPage(isChild: false))),

          _dItem(Icons.child_care_rounded, s.childrenProfiles,
              onTap: () => _navigateTo(const ViewChildPage())),

          _dItem(Icons.person_add_outlined, s.addNewChild,
              onTap: () => _navigateTo(const AddChildPage())),

          _dItem(Icons.face_outlined, s.myFaceId,
              onTap: () => _navigateTo(const FaceIdPage())),

          _dItem(
            context.isArabic ? Icons.language : Icons.language,
            context.isArabic ? 'Switch to English' : 'التبديل للعربية',
            onTap: () {
              context.read<LanguageNotifier>().toggle();
              _closeMenu();
            },
          ),

          Divider(color: _C.divider, height: 18),

          _dItem(Icons.logout_rounded, s.logOut,
              color: const Color(0xFFD32F2F),
              onTap: () async {
                _drawerCtrl.reverse();
                await context.read<AuthProvider>().logout();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (ctx, anim, _) => const LoginPage(),
                    transitionsBuilder: (ctx, anim, _, child) =>
                        FadeTransition(opacity: anim, child: child),
                    transitionDuration: const Duration(milliseconds: 350),
                  ),
                  (route) => false,
                );
              }),
        ]),
      ),
    );
  }

  Widget _dItem(IconData icon, String label,
      {Color? color, VoidCallback? onTap}) {
    final c = color ?? _C.navyMid;
    return InkWell(
      onTap: onTap ?? _closeMenu,
      borderRadius: BorderRadius.circular(11),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(children: [
          Icon(icon, size: 17, color: c),
          const SizedBox(width: 11),
          Text(label, style: TextStyle(
              color: c, fontWeight: FontWeight.w600, fontSize: 14)),
        ]),
      ),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────
  Widget _buildHero(String name) {
    final s = context.s;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(.07),
          blurRadius: 20, offset: const Offset(0, 7))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        RichText(text: TextSpan(
          style: TextStyle(color: _C.navy, fontSize: 26,
              fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -.4),
          children: [
            TextSpan(text: '${s.welcomeBackName}\n'),
            TextSpan(text: '$name!',
                style: const TextStyle(color: _C.accent)),
          ],
        )),
        const SizedBox(height: 8),
        Text(s.homeSubtitle,
            style: TextStyle(color: _C.steel, fontSize: 13.5, height: 1.5)),
        const SizedBox(height: 18),
        Row(children: [
          _heroBtn(s.viewProfile, _C.accent, Icons.person_outline_rounded,
              onTap: () => _navigateTo(const ViewEditUserPage(isChild: false))),
          const SizedBox(width: 10),
          _heroBtn(s.addChild, _C.navy, Icons.child_care_rounded,
              onTap: () => _navigateTo(const AddChildPage())),
        ]),
      ]),
    );
  }

  Widget _heroBtn(String label, Color bg, IconData icon,
      {VoidCallback? onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(13),
            boxShadow: [BoxShadow(
              color: bg.withOpacity(.32),
              blurRadius: 12, offset: const Offset(0, 5))]),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  // ── Feature cards ──────────────────────────────────────────────────────────
  Widget _buildFeatureCards(int count) {
    final s = context.s;
    final cards = [
      _CardData(s.medicalInfo, s.medicalInfoSub,
          Icons.favorite_border_rounded,
          Colors.white, _C.fieldBorder, _C.navyMid,
          onTap: () => _navigateTo(const ViewEditUserPage(isChild: false))),

      _CardData(s.childrenList, s.childrenListSub(count),
          Icons.child_care_rounded,
          Colors.white, _C.fieldBorder, _C.navyMid,
          onTap: () => _navigateTo(const ViewChildPage())),

      _CardData(s.addChildCard, s.addChildSub,
          Icons.person_add_outlined,
          _C.purpleLight, _C.purpleBorder, _C.purple,
          titleColor: _C.purple,
          onTap: () => _navigateTo(const AddChildPage())),

      _CardData(s.myFaceId, s.myFaceIdSub,
          Icons.face_outlined,
          const Color(0xFFFFF9F5), const Color(0xFFFFE0CC), _C.accent,
          titleColor: _C.accent,
          onTap: () => _navigateTo(const FaceIdPage())),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(children: [
        Row(children: [
          Expanded(child: _fCard(cards[0])),
          const SizedBox(width: 12),
          Expanded(child: _fCard(cards[1])),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _fCard(cards[2])),
          const SizedBox(width: 12),
          Expanded(child: _fCard(cards[3])),
        ]),
      ]),
    );
  }

  Widget _fCard(_CardData d) => GestureDetector(
    onTap: d.onTap,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: d.bg, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: d.border, width: 1.1),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(.05),
          blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: d.iconColor.withOpacity(.12),
            borderRadius: BorderRadius.circular(11)),
          child: Icon(d.icon, size: 19, color: d.iconColor),
        ),
        const SizedBox(height: 11),
        Text(d.title, style: TextStyle(
            color: d.titleColor ?? _C.navy,
            fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(d.subtitle, style: TextStyle(
            color: _C.steel, fontSize: 11.5, height: 1.5)),
      ]),
    ),
  );

  // ── Quick summary ──────────────────────────────────────────────────────────
  Widget _buildSummary(String name, String email, int count, String? imageUrl) {
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 13),
          child: Text(s.quickSummary, style: TextStyle(
              color: _C.navy, fontSize: 17, fontWeight: FontWeight.w800)),
        ),

        // Emergency card panel
        _panel(
          title: s.emergencyCard,
          icon: Icons.medical_information_outlined,
          iconColor: _C.accent,
          // 5. تعديل هنا: إضافة الصورة بجانب الاسم في بطاقة الملخص
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(
              children: [
                 _buildAvatar(imageUrl, name, size: 45),
                 const SizedBox(width: 12),
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(name, style: TextStyle(color: _C.navy, fontSize: 15, fontWeight: FontWeight.bold)),
                       Text(email, style: TextStyle(color: _C.steel, fontSize: 12)),
                     ],
                   ),
                 )
              ],
            ),
            const SizedBox(height: 16),
            _sRow(s.dependentsLabel, '$count'),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _navigateTo(const AddChildPage()),  
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: _C.accent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(
                    color: _C.accent.withOpacity(.32),
                    blurRadius: 12, offset: const Offset(0, 5))]),
                child: Text(s.addChild, style: const TextStyle(
                    color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 14),

        // Recent activity panel
        _panel(
          title: s.recentActivity,
          icon: Icons.history_rounded,
          iconColor: _C.navyMid,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _aRow(Icons.check_circle_outline_rounded,
                s.systemReady, const Color(0xFF2E7D32)),
            const SizedBox(height: 10),
            _aRow(Icons.child_care_rounded,
                s.childrenRegistered(count), _C.navyMid),
          ]),
        ),
      ]),
    );
  }

  Widget _panel({
    required String title, required IconData icon,
    required Color iconColor, required Widget child,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(.92),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _C.fieldBorder),
      boxShadow: [BoxShadow(
        color: const Color(0xFF3A6EA5).withOpacity(.06),
        blurRadius: 14, offset: const Offset(0, 5))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(.12),
            borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(
            color: _C.navy, fontSize: 14, fontWeight: FontWeight.w700)),
      ]),
      Divider(color: _C.divider, height: 20),
      child,
    ]),
  );

  Widget _sRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(children: [
      Text('$label:  ', style: TextStyle(color: _C.steel, fontSize: 13)),
      Expanded(child: Text(value,
          style: TextStyle(color: _C.navy, fontSize: 13, fontWeight: FontWeight.w700),
          overflow: TextOverflow.ellipsis)),
    ]),
  );

  Widget _aRow(IconData icon, String text, Color color) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text,
            style: TextStyle(color: _C.navyMid, fontSize: 13, height: 1.5))),
      ]);

  // ── Footer ─────────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
      child: Column(children: [
        Divider(color: _C.divider),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('© ${DateTime.now().year} SALAMEH System',
              style: TextStyle(color: _C.steel, fontSize: 12)),
          Row(children: [
            // Settings — سيُضاف لاحقاً
           GestureDetector(
  onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsPage()));
  },
  child: Text(s.settings, style: TextStyle(
      color: _C.navyMid, fontSize: 12, fontWeight: FontWeight.w600)),
),
            const SizedBox(width: 16),
            // Language toggle في الـ footer
            GestureDetector(
              onTap: () => context.read<LanguageNotifier>().toggle(),
              child: Text(
                context.isArabic ? 'EN' : 'AR',
                style: TextStyle(
                    color: _C.accent, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ]),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────
// Card data model
// ─────────────────────────────────────────────
class _CardData {
  final String title, subtitle;
  final IconData icon;
  final Color bg, border, iconColor;
  final Color? titleColor;
  final VoidCallback? onTap;

  const _CardData(this.title, this.subtitle, this.icon,
      this.bg, this.border, this.iconColor,
      {this.titleColor, this.onTap});
}