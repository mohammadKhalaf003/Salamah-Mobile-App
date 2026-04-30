import 'package:flutter/material.dart';
import 'dart:math' as math;
//import 'app_language.dart';
import 'paramedic_home_page.dart';
import 'add_diagnosis_page .dart';
import 'package:url_launcher/url_launcher.dart';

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
  static const divider     = Color(0xFFE8F0FA);
  static const green       = Color(0xFF10B981);
  //static const greenBg     = Color(0xFFF0FFF4);
  static const red         = Color(0xFFE11D48);
  static const redBg       = Color(0xFFFFF1F2);
  static const redBorder   = Color(0xFFFCA5A5);
  static const amber       = Color(0xFFF59E0B);
  static const amberBg     = Color(0xFFFFFBEB);
  static const amberBorder = Color(0xFFFCD34D);
  static const blue        = Color(0xFF0EA5E9);
  static const blueBg      = Color(0xFFF0F9FF);
  static const blueBorder  = Color(0xFF7DD3FC);
}

// ─────────────────────────────────────────────
// Patient data model
// ─────────────────────────────────────────────
class PatientData {
  final String name;
  final String nationalId;
  final String? birthdate;
  final String? gender;
  final String? nationality;
  final String? mobile;
  final String? email;
  final String? parentEmail;
  final String? address;
  final String? bloodType;
  final String? allergies;
  final String? chronicDiseases;
  final String? malignantHistory;
  final String? emergencyContact;
  final String? notes;
  final String? imageUrl;
  final String accuracy;

  
  
  const PatientData({
    required this.name,
    required this.nationalId, 
    this.birthdate,
    this.gender,
    this.nationality,
    this.mobile,
    this.email,
    this.parentEmail,
    this.address,
    this.bloodType,
    this.allergies,
    this.chronicDiseases,
    this.malignantHistory,
    this.emergencyContact,
    this.notes,
    this.imageUrl,
  
    this.accuracy = 'Face Scan',
  });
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
          col.withOpacity( op), col.withOpacity( 0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
    blob(Offset(w*.88 + math.sin(t*math.pi*2)*18, h*.08), w*.5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w*.08 + math.cos(t*math.pi*2+1.3)*14, h*.82), w*.55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w*.5, h*.40 + math.sin(t*math.pi*2+2)*10), w*.28, const Color(0xFFD4CCFF), .32);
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
// Patient Report Page
// ─────────────────────────────────────────────
class PatientReportPage extends StatefulWidget {
  final PatientData patient;
  final String doctorName;
  const PatientReportPage({super.key, required this.patient,required this.doctorName});
  @override
  State<PatientReportPage> createState() => _PatientReportPageState();
}

class _PatientReportPageState extends State<PatientReportPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 900))..forward();
  }

  @override
  void dispose() { _enterCtrl.dispose(); super.dispose(); }

  // ── Age calculator ────────────────────────────
  String _age(String? birthdate) {
    if (birthdate == null || birthdate.isEmpty) return 'N/A';
    try {
      final birth = DateTime.parse(birthdate);
      final today = DateTime.now();
      int age = today.year - birth.year;
      if (today.month < birth.month ||
          (today.month == birth.month && today.day < birth.day)) { age--; }
      return '$age';
    } catch (_) { return 'N/A'; }
  }

  bool _hasValue(String? v) =>
      v != null && v.isNotEmpty && v.toLowerCase() != 'none';

  Animation<double> _fade(double s, double e) => CurvedAnimation(
      parent: _enterCtrl,
      curve: Interval(s, e, curve: Curves.easeOut));
  Animation<Offset> _slide(double s, double e) =>
      Tween<Offset>(begin: const Offset(0, .15), end: Offset.zero)
          .animate(CurvedAnimation(parent: _enterCtrl,
              curve: Interval(s, e, curve: Curves.easeOutCubic)));

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildNav(p)),
              SliverToBoxAdapter(child: FadeTransition(
                opacity: _fade(.1, .5),
                child: SlideTransition(
                    position: _slide(.1, .5),
                    child: _buildHeroCard(p)))),
              SliverToBoxAdapter(child: FadeTransition(
                opacity: _fade(.25, .65),
                child: SlideTransition(
                    position: _slide(.25, .65),
                    child: _buildAlertsCard(p)))),
              SliverToBoxAdapter(child: FadeTransition(
                opacity: _fade(.4, .75),
                child: SlideTransition(
                    position: _slide(.4, .75),
                    child: _buildPersonalCard(p)))),
              SliverToBoxAdapter(child: FadeTransition(
                opacity: _fade(.55, .90),
                child: SlideTransition(
                    position: _slide(.55, .90),
                    child: _buildEmergencyCard(p)))),
              SliverToBoxAdapter(child: FadeTransition(
                opacity: _fade(.70, 1.0),
                child: SlideTransition(
                    position: _slide(.70, 1.0),
                    child: _buildDiagnosisBtn(p)))),
              SliverToBoxAdapter(child: _buildFooter()),
            ],
          ),
        ),
      ]),
    );
  }

  // ─── Nav ──────────────────────────────────────
  Widget _buildNav(PatientData p) {
    return FadeTransition(
      opacity: _fade(0, .4),
      child: Container(
        height: 60,
        margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity( .94),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _C.fieldBorder),
          boxShadow: [BoxShadow(
            color: const Color(0xFF3A6EA5).withOpacity( .08),
            blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context), 
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.fieldBorder),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 14,
              color: _C.navyMid,
            ),
          ),
        ),
          const SizedBox(width: 12),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: _C.accent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(
                color: _C.accent.withOpacity( .30),
                blurRadius: 8, offset: const Offset(0, 3))]),
            alignment: Alignment.center,
            child: const Text('S', style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900, fontSize: 17)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('Patient Report', style: TextStyle(
              color: _C.navy, fontWeight: FontWeight.w800, fontSize: 15))),
          // Accuracy badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _C.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.fieldBorder)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.verified_outlined, size: 13, color: _C.green),
              const SizedBox(width: 5),
              Text(p.accuracy, style: TextStyle(
                  color: _C.navyMid, fontSize: 11,
                  fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      ),
    );
  }

  // ─── Hero card ────────────────────────────────
  Widget _buildHeroCard(PatientData p) {
    final age = _age(p.birthdate);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A5C), Color(0xFF2D5480)]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(
          color: const Color(0xFF1A3A5C).withOpacity( .30),
          blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Stack(children: [
        // Decorative circle
        Positioned(
          top: -40, right: -40,
          child: Container(
            width: 160, height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity( .05))),
        ),
        Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity( .15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity( .25),
                width: 2,
              ),
            ),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: (p.imageUrl != null && p.imageUrl!.isNotEmpty)
                    ? Image.network(
                      p.imageUrl!.startsWith('http') 
                        ? p.imageUrl! 
                        : "http://10.0.2.2:8000/${p.imageUrl!.replaceAll(RegExp(r'^/'), '')}",
                    width: 80,
                    height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                           _buildPlaceholder(p.name),
                      )
                    : _buildPlaceholder(p.name),
              ),
            ),// 🔥 هاي كانت ناقصة عندك


            const SizedBox(width: 16),
            // Name / ID / Age
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(p.name, style: const TextStyle(
                  color: Colors.white, fontSize: 22,
                  fontWeight: FontWeight.w800, height: 1.1)),
              const SizedBox(height: 5),
              Text('National ID: ${p.nationalId}',
                  style: TextStyle(
                      color: Colors.white.withOpacity( .70),
                      fontSize: 13)),
              const SizedBox(height: 10),
              if (age != 'N/A') ...[
                Text('$age Years Old', style: const TextStyle(
                    color: Colors.white, fontSize: 20,
                    fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text('Born: ${p.birthdate ?? 'Unknown'}',
                    style: TextStyle(
                        color: Colors.white.withOpacity( .65),
                        fontSize: 12)),
              ],
            ])),
            // Blood type badge
            if (p.bloodType != null && p.bloodType!.isNotEmpty)
              Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _C.red,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [BoxShadow(
                      color: _C.red.withOpacity( .40),
                      blurRadius: 12, offset: const Offset(0, 4))]),
                  child: Column(children: [
                    Icon(Icons.bloodtype_outlined,
                        size: 18, color: Colors.white),
                    const SizedBox(height: 4),
                    Text(p.bloodType!, style: const TextStyle(
                        color: Colors.white, fontSize: 18,
                        fontWeight: FontWeight.w900)),
                  ]),
                ),
              ]),
          ]),
        ),
      ]),
    );
  }
  Widget _buildPlaceholder(String name) {
  return Center(
    child: Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'P',
      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
      ),
   );
  }

  // ─── Critical health alerts ───────────────────
  Widget _buildAlertsCard(PatientData p) {
    final hasAllergy  = _hasValue(p.allergies);
    final hasChronic  = _hasValue(p.chronicDiseases);
    final hasMalig    = _hasValue(p.malignantHistory);
    if (!hasAllergy && !hasChronic && !hasMalig) return const SizedBox.shrink();

    return _card(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      icon: Icons.warning_amber_rounded,
      iconColor: _C.red,
      title: 'Critical Health Alerts',
      child: Column(children: [
        _dataRow('Allergies', p.allergies ?? 'None',
            valueColor: hasAllergy ? _C.red : _C.green),
        _dataRow('Chronic Conditions', p.chronicDiseases ?? 'None',
            valueColor: hasChronic ? _C.red : _C.navy),
        _dataRow('Malignant History', p.malignantHistory ?? 'None',
            valueColor: hasMalig ? _C.blue : _C.navy,
            last: true),

        if (hasAllergy) ...[
          const SizedBox(height: 10),
          _alertBox(
            color: _C.red, bg: _C.redBg, border: _C.redBorder,
            icon: Icons.warning_rounded,
            text: '⚠️ ALLERGY ALERT: Sensitive to ${p.allergies}.',
          ),
        ],
        
        if (hasChronic) ...[
          const SizedBox(height: 8),
          _alertBox(
            color: _C.amber, bg: _C.amberBg, border: _C.amberBorder,
            icon: Icons.local_hospital_outlined,
            text: '🩺 MEDICAL ALERT: Patient has ${p.chronicDiseases}.',
          ),
        ],
        if (hasMalig) ...[
          const SizedBox(height: 8),
          _alertBox(
            color: _C.blue, bg: _C.blueBg, border: _C.blueBorder,
            icon: Icons.biotech_outlined,
            text: '🔬 CLINICAL ALERT: Malignant History: ${p.malignantHistory}.',
          ),
        ],
      ]),
    );
  }

  // ─── Personal details card ────────────────────
  Widget _buildPersonalCard(PatientData p) {
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      icon: Icons.person_outline_rounded,
      iconColor: _C.accent,
      title: 'Personal Details',
      child: Column(children: [
        _dataRow('Gender',      p.gender      ?? 'Not Specified'),
        _dataRow('Nationality', p.nationality ?? 'Jordanian'),
        _dataRow('Mobile',      p.mobile      ?? 'N/A'),
        _dataRow('Email',       p.email       ?? 'N/A'),
        _dataRow('Guardian Email', p.parentEmail ?? 'N/A'),
        _dataRow('Address',     p.address     ?? 'Not Provided', last: true),
      ]),
    );
  }

  // ─── Emergency reporting card ─────────────────
  Widget _buildEmergencyCard(PatientData p) {
    return _card(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      icon: Icons.phone_in_talk_outlined,
      iconColor: _C.accent,
      title: 'Emergency Reporting',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text('Guardian Emergency Contact:',
            style: TextStyle(color: _C.steel, fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        // Tappable phone
        GestureDetector(
          onTap: () async {
            final Uri launchUri = Uri(
              scheme: 'tel',
              path: p.emergencyContact?.replaceAll(RegExp(r'[^0-9+]'), '') ?? '',
            );
            
            // استخدام launchUrl مباشرة بدون فحص canLaunchUrl (أحياناً الفحص يعطي false في الأجهزة الجديدة)
            try {
              await launchUrl(launchUri, mode: LaunchMode.externalApplication);
            } catch (e) {
              debugPrint('خطأ في فتح الاتصال: $e');
            }
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_C.accent, const Color(0xFFFF8A3D)]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(
                color: _C.accent.withOpacity( .35),
                blurRadius: 12, offset: const Offset(0, 5))]),
            child: Row(children: [
              const Icon(Icons.phone_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(p.emergencyContact ?? 'N/A',
                  style: const TextStyle(color: Colors.white,
                      fontSize: 20, fontWeight: FontWeight.w900)),
              const Spacer(),
              const Icon(Icons.call_made_rounded, color: Colors.white70, size: 16), // سهم صغير للدلالة على الاتصال
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Text('Notes:', style: TextStyle(color: _C.steel,
            fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _C.fieldBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _C.fieldBorder)),
          child: Text(
            '"${p.notes ?? 'No special instructions recorded.'}"',
            style: TextStyle(color: _C.navyMid, fontSize: 13,
                fontStyle: FontStyle.italic, height: 1.5),
          ),
        ),
      ]),
    );
  }
  // ─── Add Diagnosis button ──────────────────────
  Widget _buildDiagnosisBtn(PatientData p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                AddDiagnosisPage(patient: p, doctorName: widget.doctorName,),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic)),
                      child: child,
                    ),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        ),
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity( .40),
              blurRadius: 20, offset: const Offset(0, 8),
            )],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity( .20),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.add_circle_outline_rounded,
                    size: 17, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Text('Add Diagnosis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .3,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Footer ───────────────────────────────────
  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 36),
      child: Column(children: [
        Divider(color: _C.divider),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.verified_rounded, size: 13, color: _C.steel),
          const SizedBox(width: 6),
          Text(
            'Verified via SALAMEH System • '
            '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: TextStyle(color: _C.steel, fontSize: 11),
          ),
        ]),
      ]),
    );
  }

  // ─── Reusable card wrapper ────────────────────
  Widget _card({
    required EdgeInsets margin,
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .93),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .07),
          blurRadius: 16, offset: const Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Card header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: _C.fieldBg.withOpacity( .6),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22))),
          child: Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: iconColor.withOpacity( .12),
                borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(
                color: _C.navy, fontSize: 14,
                fontWeight: FontWeight.w700)),
          ]),
        ),
        Divider(color: _C.divider, height: 1),
        Padding(padding: const EdgeInsets.all(16), child: child),
      ]),
    );
  }

  // ─── Data row ─────────────────────────────────
  Widget _dataRow(String label, String value,
      {Color? valueColor, bool last = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Expanded(flex: 2, child: Text(label, style: TextStyle(
              color: _C.steel, fontSize: 13,
              fontWeight: FontWeight.w600))),
          Expanded(flex: 3, child: Text(value,
              textAlign: TextAlign.end,
              style: TextStyle(
                  color: valueColor ?? _C.navy,
                  fontSize: 13, fontWeight: FontWeight.w700))),
        ]),
        if (!last) ...[
          const SizedBox(height: 10),
          Divider(color: _C.divider, height: 1),
        ],
      ]),
    );
  }

  // ─── Alert box ────────────────────────────────
  Widget _alertBox({
    required Color color, required Color bg, required Color border,
    required IconData icon, required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(13),
        border: Border(left: BorderSide(color: color, width: 4)),
        boxShadow: [BoxShadow(
          color: color.withOpacity( .08),
          blurRadius: 8, offset: const Offset(0, 3))]),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 9),
        Expanded(child: Text(text,
            style: TextStyle(
                color: color, fontSize: 12.5,
                fontWeight: FontWeight.w800, height: 1.4))),
      ]),
    );
  }
}