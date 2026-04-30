import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../shared/app_language.dart';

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
  static const noteBg      = Color(0xFFF0F6FF);
  static const calloutBg   = Color(0xFFEEF5FF);
  static const calloutBorder = Color(0xFFB8D4F5);
  static const divider     = Color(0xFFE0ECFA);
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
      canvas.drawCircle(c, r,
        Paint()..shader = RadialGradient(colors: [
          col.withOpacity(op), col.withOpacity(0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }

    blob(Offset(w * .88 + math.sin(t * math.pi * 2) * 18,
                h * .06 + math.cos(t * math.pi * 2) * 10),
        w * .5, const Color(0xFFFFD4B8), .55);

    blob(Offset(w * .08 + math.cos(t * math.pi * 2 + 1.3) * 12,
                h * .85 + math.sin(t * math.pi * 2 + 1.3) * 14),
        w * .55, const Color(0xFFB8D8FF), .50);

    blob(Offset(w * .15 + math.sin(t * math.pi * 2 + 2.1) * 8,
                h * .3  + math.cos(t * math.pi * 2 + 2.1) * 12),
        w * .28, const Color(0xFFD4CCFF), .36);
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

// ─────────────────────────────────────────────
// Terms & Conditions Page
// ─────────────────────────────────────────────
class TermsPage extends StatefulWidget {
  const TermsPage({super.key});
  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage>
    with TickerProviderStateMixin {

  late final AnimationController _bgCtrl;
  late final AnimationController _enterCtrl;
  late final AnimationController _logoCtrl;

  late final Animation<double> _logoBounce;
  late final Animation<double> _headerFade;
  late final Animation<Offset>  _headerSlide;

  final _scrollCtrl = ScrollController();

  // Section keys for TOC jumping
  final List<GlobalKey> _sectionKeys =
      List.generate(15, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 9))..repeat();

    _enterCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 850));
    _logoBounce = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));

    _headerFade = CurvedAnimation(parent: _enterCtrl,
        curve: const Interval(0, .55, curve: Curves.easeOut));
    _headerSlide = Tween<Offset>(
            begin: const Offset(0, .18), end: Offset.zero)
        .animate(CurvedAnimation(parent: _enterCtrl,
            curve: const Interval(0, .55, curve: Curves.easeOutCubic)));

    _logoCtrl.forward();
    Future.delayed(
        const Duration(milliseconds: 60), _enterCtrl.forward);

    _scrollCtrl.addListener(() {
      final show = _scrollCtrl.offset > 300;
      if (show != _showFab) setState(() => _showFab = show);
    });
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _enterCtrl.dispose();
    _logoCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool _showFab = false;

  void _scrollToTop() {
    _scrollCtrl.animateTo(0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic);
  }

  void _jumpTo(int sectionIndex) {
    final ctx = _sectionKeys[sectionIndex].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.05);
    }
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: AnimatedSlide(
        offset: _showFab ? Offset.zero : const Offset(0, 1.5),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _showFab ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 280),
          child: GestureDetector(
            onTap: _scrollToTop,
            child: Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: _C.accent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: _C.accent.withOpacity(.45),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(children: [
          // Light pearl gradient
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
          SafeArea(
            child: CustomScrollView(
              controller: _scrollCtrl,
              slivers: [
                SliverToBoxAdapter(child: _buildTopBar()),
                SliverToBoxAdapter(child: _buildHero()),
                SliverToBoxAdapter(child: _buildNoticeCard()),
                SliverToBoxAdapter(child: _buildToc()),
                SliverToBoxAdapter(child: _buildAllSections()),
                SliverToBoxAdapter(child: _buildFooter()),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ─── Top bar ──────────────────────────────────
  Widget _buildTopBar() {
    return FadeTransition(
      opacity: _headerFade,
      child: SlideTransition(
        position: _headerSlide,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(children: [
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
            Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.s.appName, style: TextStyle(
                    color: _C.navy, fontWeight: FontWeight.w800,
                    fontSize: 14, letterSpacing: 3.2)),
                Text(context.s.appTagline,
                    style: TextStyle(color: _C.steel, fontSize: 10,
                        fontWeight: FontWeight.w500)),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: _C.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _C.fieldBorder, width: 1.1),
                ),
                child: Text(context.s.back, style: TextStyle(
                    color: _C.navyMid, fontSize: 13,
                    fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ─── Hero ────────────────────────────────────
  Widget _buildHero() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.1, .6, curve: Curves.easeOut)),
      child: SlideTransition(
        position: Tween<Offset>(
                begin: const Offset(0, .15), end: Offset.zero)
            .animate(CurvedAnimation(parent: _enterCtrl,
                curve: const Interval(.1, .6,
                    curve: Curves.easeOutCubic))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Container(
              width: 50, height: 50,
              decoration: BoxDecoration(
                color: _C.accentLight,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                    color: _C.accent.withOpacity(.22), width: 1.2),
              ),
              child: Icon(Icons.gavel_rounded,
                  size: 24, color: _C.accent),
            ),
            const SizedBox(height: 16),
            Text(context.s.termsTitle, style: TextStyle(
                color: _C.navy, fontSize: 36,
                fontWeight: FontWeight.w800, height: 1.12,
                letterSpacing: -0.8)),
            const SizedBox(height: 10),
            Text(context.s.termsSubtitle,
                style: TextStyle(color: _C.steel, fontSize: 14,
                    height: 1.5)),
            const SizedBox(height: 18),
            // Meta row
            Row(children: [
              _metaBadge(context.s.lastUpdated, '[Add Date]'),
              const SizedBox(width: 10),
              _metaBadge(context.s.version, '1.0'),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _metaBadge(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: _C.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.fieldBorder, width: 1.1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text(label, style: TextStyle(
            fontSize: 10, color: _C.steel,
            fontWeight: FontWeight.w600, letterSpacing: .8)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(
            fontSize: 13, color: _C.navy,
            fontWeight: FontWeight.w700)),
      ]),
    );
  }

  // ─── Important notice card ────────────────────
  Widget _buildNoticeCard() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.2, .7, curve: Curves.easeOut)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _C.accent.withOpacity(.08),
                _C.accent.withOpacity(.04),
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: _C.accent.withOpacity(.20), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: _C.accentLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.warning_amber_rounded,
                    size: 18, color: _C.accent),
              ),
              const SizedBox(width: 10),
              Text(context.s.importantNotice, style: TextStyle(
                  color: _C.accent, fontSize: 15,
                  fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 12),
            Text('Salameh supports identity retrieval and emergency '
                'assistance workflows. It is ',
                style: TextStyle(
                    color: _C.navy, fontSize: 13.5, height: 1.5)),
            Text('not a medical device',
                style: TextStyle(color: _C.accent,
                    fontWeight: FontWeight.w700, fontSize: 13.5)),
            Text(' and does not replace professional medical advice '
                'or emergency services.',
                style: TextStyle(
                    color: _C.navy, fontSize: 13.5, height: 1.5)),
            const SizedBox(height: 12),
            _bullet('If life is at risk, call local emergency services immediately.'),
            const SizedBox(height: 6),
            _bullet('Accuracy may vary depending on image quality and conditions.'),
          ]),
        ),
      ),
    );
  }

  // ─── Table of contents ────────────────────────
  static const _tocItems = [
    'Acceptance of Terms',
    'About Salameh',
    'Eligibility & Accounts',
    'Consent & Authorized Use',
    'Biometric & Sensitive Data',
    'Emergency Use Disclaimer',
    'Accuracy & Limitations',
    'Acceptable Use',
    'Intellectual Property',
    'Privacy & Data Handling',
    'Security',
    'Suspension & Termination',
    'Limitation of Liability',
    'Governing Law',
    'Contact',
  ];

  Widget _buildToc() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.3, .8, curve: Curves.easeOut)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.80),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _C.fieldBorder, width: 1.1),
            boxShadow: [BoxShadow(
              color: const Color(0xFF3A6EA5).withOpacity(.06),
              blurRadius: 20, offset: const Offset(0, 6))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(children: [
              Icon(Icons.list_alt_rounded, size: 18, color: _C.accent),
              const SizedBox(width: 8),
              Text(context.s.tocTitle, style: TextStyle(
                  color: _C.navy, fontSize: 15,
                  fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 14),
            ...List.generate(context.s.tocItems.length, (i) =>
              GestureDetector(
                onTap: () => _jumpTo(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Container(
                      width: 24, height: 24,
                      decoration: BoxDecoration(
                        color: _C.fieldBg,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                            color: _C.fieldBorder, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text('${i + 1}', style: TextStyle(
                          fontSize: 10, color: _C.navyMid,
                          fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_tocItems[i],
                        style: TextStyle(
                            color: _C.navyMid, fontSize: 13.5,
                            fontWeight: FontWeight.w500))),
                    Icon(Icons.chevron_right_rounded,
                        size: 16, color: _C.steel),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ─── All sections ─────────────────────────────
  Widget _buildAllSections() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.82),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _C.fieldBorder, width: 1.1),
          boxShadow: [BoxShadow(
            color: const Color(0xFF3A6EA5).withOpacity(.07),
            blurRadius: 24, offset: const Offset(0, 8))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            _section(0, '1. Acceptance of Terms', [
              _para('By accessing or using Salameh (the "Service"), you agree to '
                  'these Terms & Conditions ("Terms"). If you do not agree, do not '
                  'use the Service.'),
            ]),

            _section(1, '2. About Salameh', [
              _para('Salameh is designed to help authorized users retrieve '
                  'identity-related information and display emergency-relevant '
                  'profile data (e.g., name, basic identifiers, and optionally '
                  'medical notes) to support faster assistance workflows.'),
              _note('The Service may include face/biometric matching features used '
                  'only for identification assistance and account features '
                  '(subject to your consent and applicable law).'),
            ]),

            _section(2, '3. Eligibility & Accounts', [
              _bullets([
                'You must be at least 18 years old, or have guardian consent where legally required.',
                'You are responsible for all activity under your account and for keeping credentials secure.',
                'You agree to provide accurate information and keep it updated.',
              ]),
            ]),

            _section(3, '4. Consent & Authorized Use', [
              _para('You may only use Salameh in authorized scenarios. You agree that:'),
              _bullets([
                'You will not scan, upload, or process anyone\'s data without proper legal authority or consent, unless an emergency exception applies under local law.',
                'If you are an organization (clinic, hospital, responder team), you will ensure your staff are trained and authorized.',
                'You will comply with all applicable privacy, data protection, and medical confidentiality rules.',
              ]),
            ]),

            _section(4, '5. Biometric & Sensitive Data', [
              _para('Salameh may process biometric identifiers (e.g., face templates) '
                  'and sensitive data (e.g., medical notes, allergies) if you choose to '
                  'provide them.'),
              _callout('What you agree to', [
                'Biometric processing occurs only with your explicit consent (or as permitted by law for emergency response).',
                'You understand biometric matching is probabilistic and may produce false matches or misses.',
                'You can request deletion of your biometric data as described in the Privacy section.',
              ]),
            ]),

            _section(5, '6. Emergency Use Disclaimer', [
              _para('Salameh is intended to assist — not replace — professional judgment. In emergencies:'),
              _bullets([
                'Always follow official emergency protocols.',
                'Do not delay medical care while waiting for identification results.',
                'Displayed information may be incomplete or outdated.',
              ]),
            ]),

            _section(6, '7. Accuracy & Limitations', [
              _para('The Service may use AI/ML technologies. Results depend on many '
                  'factors such as lighting, camera quality, occlusion, and dataset '
                  'limitations. We do not guarantee that:'),
              _bullets([
                'a match will be found,',
                'a match is correct, or',
                'the displayed information is current.',
              ]),
              _note('You agree to verify identity and critical medical information '
                  'through appropriate procedures when required.'),
            ]),

            _section(7, '8. Acceptable Use', [
              _para('You must not:'),
              _bullets([
                'Use the Service for surveillance, harassment, discrimination, or unlawful profiling.',
                'Attempt to bypass security, rate limits, or access controls.',
                'Upload malicious files or attempt reverse engineering of the Service.',
                'Use the Service in a way that violates the rights of others.',
              ]),
            ]),

            _section(8, '9. Intellectual Property', [
              _para('Salameh, its logos, UI, code, and content are owned by '
                  '[Your Company/Team Name] and protected by applicable intellectual '
                  'property laws. You receive a limited, non-exclusive, '
                  'non-transferable license to use the Service according to these Terms.'),
            ]),

            _section(9, '10. Privacy & Data Handling', [
              _para('Your use of Salameh is also governed by our Privacy Policy. In general:'),
              _bullets([
                'We collect only data needed to provide and improve the Service.',
                'We may store identity data, audit logs, and emergency profile details as configured by the user/organization.',
                'We may use third-party services (hosting, analytics, notifications) as necessary to operate the platform.',
              ]),
              _callout('Data deletion requests', [
                'You may request deletion of your account and associated data by contacting us at [support@email.com]. Some data (like audit logs) may be retained if required for legal, security, or compliance reasons.',
              ]),
            ]),

            _section(10, '11. Security', [
              _para('We implement reasonable technical and organizational measures to '
                  'protect the Service. However, no system is 100% secure. You agree to:'),
              _bullets([
                'Use strong passwords and keep credentials confidential.',
                'Notify us immediately if you suspect unauthorized access.',
                'Follow your organization\'s security policies if you are using Salameh through an institution.',
              ]),
            ]),

            _section(11, '12. Suspension & Termination', [
              _para('We may suspend or terminate your access if you violate these Terms, '
                  'misuse biometric features, or create risk to users. Upon termination, '
                  'your right to use the Service ends immediately.'),
            ]),

            _section(12, '13. Limitation of Liability', [
              _para('To the maximum extent permitted by law, Salameh and its team are '
                  'not liable for any indirect, incidental, or consequential damages '
                  'arising from use of the Service, including misidentification, missed '
                  'identification, or reliance on displayed data.'),
              _note('The Service is provided on an "as is" and "as available" basis, '
                  'without warranties of any kind.'),
            ]),

            _section(13, '14. Governing Law', [
              _para('These Terms are governed by the laws of [Jordan / Your Jurisdiction], '
                  'without regard to conflict of law principles. Any disputes will be '
                  'handled by the competent courts in [City, Country].'),
            ]),

            _section(14, '15. Contact', [
              _para('If you have any questions about these Terms, contact us:'),
              _contactBlock(),
            ]),

          ],
        ),
      ),
    );
  }

  // ─── Section builder ──────────────────────────
  Widget _section(int index, String title, List<Widget> children) {
    return Container(
      key: _sectionKeys[index],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (index > 0) ...[
            Divider(color: _C.divider, thickness: 1, height: 32),
          ] else
            const SizedBox(height: 4),
          Text(title, style: TextStyle(
              color: _C.navy, fontSize: 16,
              fontWeight: FontWeight.w700, letterSpacing: -.2)),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _para(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: TextStyle(
        color: _C.navyMid, fontSize: 13.5, height: 1.65)),
  );

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.noteBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.fieldBorder, width: 1),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.info_outline_rounded,
              size: 15, color: _C.steel)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TextStyle(
            color: _C.navyMid, fontSize: 13, height: 1.55))),
      ]),
    ),
  );

  Widget _callout(String title, List<String> items) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.calloutBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _C.calloutBorder, width: 1.1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(
            color: _C.navy, fontSize: 13,
            fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...items.map((t) => _bullet(t)),
      ]),
    ),
  );

  Widget _bullets(List<String> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: items.map((t) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: _bullet(t),
    )).toList(),
  );

  Widget _bullet(String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Container(
          width: 5, height: 5,
          decoration: BoxDecoration(
            color: _C.accent, shape: BoxShape.circle),
        ),
      ),
      const SizedBox(width: 9),
      Expanded(child: Text(text, style: TextStyle(
          color: _C.navyMid, fontSize: 13.5, height: 1.6))),
    ],
  );

  Widget _contactBlock() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _C.fieldBg,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _C.fieldBorder, width: 1.1),
    ),
    child: Column(children: [
      _contactRow(Icons.business_outlined,   'Company', '[Your Company/Team Name]'),
      const SizedBox(height: 10),
      _contactRow(Icons.mail_outline_rounded,'Email',   '[support@email.com]'),
      const SizedBox(height: 10),
      _contactRow(Icons.location_on_outlined,'Address', '[Optional]'),
    ]),
  );

  Widget _contactRow(IconData icon, String label, String value) =>
    Row(children: [
      Icon(icon, size: 16, color: _C.steel),
      const SizedBox(width: 10),
      Text('$label:  ', style: TextStyle(
          color: _C.steel, fontSize: 13,
          fontWeight: FontWeight.w500)),
      Expanded(child: Text(value, style: TextStyle(
          color: _C.navy, fontSize: 13,
          fontWeight: FontWeight.w700))),
    ]);

  // ─── Footer ───────────────────────────────────
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(children: [
        Divider(color: _C.divider, thickness: 1),
        const SizedBox(height: 14),
        Text.rich(TextSpan(
          style: TextStyle(fontSize: 12, color: _C.steel),
          children: [
            const TextSpan(text: '© 2026 Salameh. All rights reserved.  •  '),
            TextSpan(text: context.s.support,
                style: TextStyle(color: _C.navyMid,
                    fontWeight: FontWeight.w600)),
            const TextSpan(text: '  •  '),
            TextSpan(text: context.s.privacy,
                style: TextStyle(color: _C.navyMid,
                    fontWeight: FontWeight.w600)),
          ],
        )),
      ]),
    );
  }
}