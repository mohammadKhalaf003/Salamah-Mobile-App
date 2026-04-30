import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'patient_report_page.dart';
import '../../shared/app_language.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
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
  static const focusBorder = Color(0xFF4A90D9);
  static const divider     = Color(0xFFE8F0FA);
  static const green       = Color(0xFF27AE60);
  static const greenBg     = Color(0xFFF0FFF4);
  //static const greenBorder = Color(0xFFB2DFCC);
  static const red         = Color(0xFFE11D48);
  static const redBg       = Color(0xFFFFF1F2);
  static const redBorder   = Color(0xFFFCA5A5);
  static const amber       = Color(0xFFF59E0B);
  //static const amberBg     = Color(0xFFFFFBEB);
  //static const amberBorder = Color(0xFFFCD34D);
  static const blue        = Color(0xFF0EA5E9);
  //static const blueBg      = Color(0xFFF0F9FF);
  //static const blueBorder  = Color(0xFF7DD3FC);
}

// ─────────────────────────────────────────────
// Background painter
// ─────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    void blob(Offset c, double r, Color col, double op) {
      canvas.drawCircle(c, r, Paint()
        ..shader = RadialGradient(colors: [
          col.withOpacity( op),
          col.withOpacity( 0),
        ]).createShader(Rect.fromCircle(center: c, radius: r)));
    }
    blob(Offset(w * .88 + math.sin(t * math.pi * 2) * 18, h * .08),
        w * .5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w * .08 + math.cos(t * math.pi * 2 + 1.3) * 14, h * .82),
        w * .55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w * .5, h * .40 + math.sin(t * math.pi * 2 + 2) * 10),
        w * .28, const Color(0xFFD4CCFF), .32);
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
      vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => CustomPaint(
        painter: _BgPainter(_ctrl.value),
        child: Container(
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
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Focus-aware field notifier
// ─────────────────────────────────────────────
class _FocusNotifier extends ValueNotifier<bool> {
  final FocusNode node;
  _FocusNotifier(this.node) : super(node.hasFocus) {
    node.addListener(_update);
  }
  void _update() => value = node.hasFocus;
  @override
  void dispose() {
    node.removeListener(_update);
    super.dispose();
  }
}

// ─────────────────────────────────────────────
// Add Diagnosis Page
// ─────────────────────────────────────────────
class _Gov {
  final String name, nameAr;
  final String icon;
  final List<Map<String, String>> hospitals;
  const _Gov(this.name, this.nameAr, this.icon, this.hospitals);
}
// ─────────────────────────────────────────────
// Amman hospitals

final List<_Gov> _governorates = [
  _Gov('Amman', 'عمّان', '🏙️', [
    {'name': 'Jordan University Hospital',   'nameAr': 'مستشفى الجامعة الأردنية',     'area': 'Jubeiha',    'areaAr': 'الجبيهة'},
    {'name': 'King Hussein Medical Center',  'nameAr': 'مركز الملك حسين الطبي',       'area': 'Marka',      'areaAr': 'ماركا'},
    {'name': 'Al-Bashir Hospital',           'nameAr': 'مستشفى البشير',                'area': 'Hashmi',     'areaAr': 'الهاشمي'},
    {'name': 'Prince Hamzah Hospital',       'nameAr': 'مستشفى الأمير حمزة',           'area': 'Sahab',      'areaAr': 'سحاب'},
    {'name': 'Queen Alia Military Hospital', 'nameAr': 'مستشفى الملكة علياء العسكري',  'area': 'Marka',      'areaAr': 'ماركا'},
    {'name': 'Al-Khalidi Medical Center',    'nameAr': 'المركز الطبي الخالدي',         'area': 'Shmeisani',  'areaAr': 'الشميساني'},
    {'name': 'Arab Medical Center',          'nameAr': 'المركز الطبي العربي',          'area': 'Abdoun',     'areaAr': 'عبدون'},
    {'name': 'Al-Istishari Hospital',        'nameAr': 'مستشفى الاستشاري',             'area': 'Rabyeh',     'areaAr': 'الرابية'},
    {'name': 'Islamic Hospital',             'nameAr': 'المستشفى الإسلامي',            'area': 'Sweileh',    'areaAr': 'صويلح'},
    {'name': 'Jordan Hospital',              'nameAr': 'مستشفى الأردن',                'area': 'Shmeisani',  'areaAr': 'الشميساني'},
    {'name': 'Specialty Hospital',           'nameAr': 'مستشفى التخصصي',              'area': 'Khalda',     'areaAr': 'خلدا'},
    {'name': 'Al-Essra Hospital',            'nameAr': 'مستشفى الإسراء',               'area': 'Gardens',    'areaAr': 'الجاردنز'},
    {'name': 'Palestine Hospital',           'nameAr': 'مستشفى فلسطين',               'area': 'Sweifieh',   'areaAr': 'الصويفية'},
    {'name': 'Al-Yamama Hospital',           'nameAr': 'مستشفى اليمامة',               'area': 'Abdali',     'areaAr': 'العبدلي'},
    {'name': 'Farah Hospital',               'nameAr': 'مستشفى فرح',                  'area': 'Marj Al-Hamam', 'areaAr': 'مرج الحمام'},
  ]),
  _Gov('Zarqa', 'الزرقاء', '🏭', [
    {'name': 'Princess Basma Hospital',      'nameAr': 'مستشفى الأميرة بسمة',         'area': 'Zarqa',      'areaAr': 'الزرقاء'},
    {'name': 'Al-Zarqa Government Hospital', 'nameAr': 'مستشفى الزرقاء الحكومي',      'area': 'Zarqa',      'areaAr': 'الزرقاء'},
    {'name': 'Al-Fakhri Hospital',           'nameAr': 'مستشفى الفخري',               'area': 'Zarqa',      'areaAr': 'الزرقاء'},
  ]),
  _Gov('Irbid', 'إربد', '🌿', [
    {'name': 'King Abdullah University Hospital', 'nameAr': 'مستشفى الملك عبدالله الجامعي', 'area': 'Irbid', 'areaAr': 'إربد'},
    {'name': 'Princess Basma Teaching Hospital',  'nameAr': 'مستشفى الأميرة بسمة التعليمي', 'area': 'Irbid', 'areaAr': 'إربد'},
    {'name': 'Irbid Government Hospital',         'nameAr': 'مستشفى إربد الحكومي',           'area': 'Irbid', 'areaAr': 'إربد'},
  ]),
  _Gov('Aqaba', 'العقبة', '🌊', [
    {'name': 'Aqaba Government Hospital',    'nameAr': 'مستشفى العقبة الحكومي',        'area': 'Aqaba',      'areaAr': 'العقبة'},
    {'name': 'Jordan Red Sea Hospital',      'nameAr': 'مستشفى البحر الأحمر الأردني',  'area': 'Aqaba',      'areaAr': 'العقبة'},
  ]),
  _Gov('Balqa', 'البلقاء', '🏔️', [
    {'name': 'Al-Salt Government Hospital',  'nameAr': 'مستشفى السلط الحكومي',         'area': 'Salt',       'areaAr': 'السلط'},
    {'name': 'Prince Faisal Military Hospital', 'nameAr': 'مستشفى الأمير فيصل العسكري', 'area': 'Salt',     'areaAr': 'السلط'},
  ]),
  _Gov('Karak', 'الكرك', '🏰', [
    {'name': 'Karak Government Hospital',    'nameAr': 'مستشفى الكرك الحكومي',         'area': 'Karak',      'areaAr': 'الكرك'},
    {'name': 'Al-Hussein Hospital Karak',    'nameAr': 'مستشفى الحسين الكرك',          'area': 'Karak',      'areaAr': 'الكرك'},
  ]),
  _Gov('Mafraq', 'المفرق', '🌵', [
    {'name': 'Mafraq Government Hospital',   'nameAr': 'مستشفى المفرق الحكومي',        'area': 'Mafraq',     'areaAr': 'المفرق'},
    {'name': 'Royal Medical Services Mafraq','nameAr': 'الخدمات الطبية الملكية المفرق', 'area': 'Mafraq',    'areaAr': 'المفرق'},
  ]),
  _Gov('Jerash', 'جرش', '🏛️', [
    {'name': 'Jerash Government Hospital',   'nameAr': 'مستشفى جرش الحكومي',           'area': 'Jerash',     'areaAr': 'جرش'},
  ]),
  _Gov('Ajloun', 'عجلون', '🌲', [
    {'name': 'Ajloun Government Hospital',   'nameAr': 'مستشفى عجلون الحكومي',         'area': 'Ajloun',     'areaAr': 'عجلون'},
  ]),
  _Gov('Madaba', 'مادبا', '🎨', [
    {'name': 'Madaba Government Hospital',   'nameAr': 'مستشفى مادبا الحكومي',         'area': 'Madaba',     'areaAr': 'مادبا'},
  ]),
  _Gov('Tafileh', 'الطفيلة', '🌾', [
    {'name': 'Tafileh Government Hospital',  'nameAr': 'مستشفى الطفيلة الحكومي',       'area': 'Tafileh',    'areaAr': 'الطفيلة'},
  ]),
  _Gov('Maan', 'معان', '🏜️', [
    {'name': 'Maan Government Hospital',     'nameAr': 'مستشفى معان الحكومي',          'area': 'Maan',       'areaAr': 'معان'},
  ]),
];


final Map<String, String> hospitalEmails = {
  "Jordan University Hospital": "medicalSystemJo@gmail.com",
  "King Hussein Medical Center": "medicalSystemJo@gmail.com",
  "Al-Bashir Hospital": "medicalSystemJo@gmail.com",
  "Prince Hamzah Hospital": "medicalSystemJo@gmail.com",
  "Queen Alia Military Hospital": "medicalSystemJo@gmail.com",
  "Al-Khalidi Medical Center": "medicalSystemJo@gmail.com",
  "Arab Medical Center": "medicalSystemJo@gmail.com",
  "Al-Istishari Hospital": "medicalSystemJo@gmail.com",
  "Islamic Hospital": "medicalSystemJo@gmail.com",
  "Jordan Hospital": "medicalSystemJo@gmail.com",
  "Specialty Hospital": "medicalSystemJo@gmail.com",
  "Al-Essra Hospital": "medicalSystemJo@gmail.com",
  "Palestine Hospital": "medicalSystemJo@gmail.com",
  "Al-Yamama Hospital": "medicalSystemJo@gmail.com",
  "Farah Hospital": "medicalSystemJo@gmail.com",

  "Princess Basma Hospital": "medicalSystemJo@gmail.com",
  "Al-Zarqa Government Hospital": "medicalSystemJo@gmail.com",
  "Al-Fakhri Hospital": "medicalSystemJo@gmail.com",

  "King Abdullah University Hospital": "medicalSystemJo@gmail.com",
  "Princess Basma Teaching Hospital": "medicalSystemJo@gmail.com",
  "Irbid Government Hospital": "medicalSystemJo@gmail.com",

  "Aqaba Government Hospital": "medicalSystemJo@gmail.com",
  "Jordan Red Sea Hospital": "medicalSystemJo@gmail.com",

  "Al-Salt Government Hospital": "medicalSystemJo@gmail.com",
  "Prince Faisal Military Hospital": "medicalSystemJo@gmail.com",

  "Karak Government Hospital": "medicalSystemJo@gmail.com",
  "Al-Hussein Hospital Karak": "medicalSystemJo@gmail.com",

  "Mafraq Government Hospital": "medicalSystemJo@gmail.com",
  "Royal Medical Services Mafraq": "medicalSystemJo@gmail.com",

  "Jerash Government Hospital": "medicalSystemJo@gmail.com",

  "Ajloun Government Hospital": "medicalSystemJo@gmail.com",

  "Madaba Government Hospital": "medicalSystemJo@gmail.com",

  "Tafileh Government Hospital": "medicalSystemJo@gmail.com",

  "Maan Government Hospital": "medicalSystemJo@gmail.com",
};

class AddDiagnosisPage extends StatefulWidget {
  final PatientData patient;
  final String doctorName;
  const AddDiagnosisPage({super.key, required this.patient,required this.doctorName,});

  @override
  State<AddDiagnosisPage> createState() => _AddDiagnosisPageState();
}

class _AddDiagnosisPageState extends State<AddDiagnosisPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;

  // ── Form controllers ──────────────────────────
  final _chiefComplaintCtrl = TextEditingController();
  final _vitalBpCtrl        = TextEditingController();
  final _vitalPulseCtrl     = TextEditingController();
  final _vitalRrCtrl        = TextEditingController();
  final _vitalTempCtrl      = TextEditingController();
  final _vitalSpo2Ctrl      = TextEditingController();
  final _vitalGcsCtrl       = TextEditingController();
  final _symptomsCtrl       = TextEditingController();
  final _mechanismCtrl      = TextEditingController();
  final _treatmentCtrl      = TextEditingController();
  final _medicationsCtrl    = TextEditingController();
  final _ivAccessCtrl       = TextEditingController();
  final _diagnosisCtrl      = TextEditingController();
  final _handoverNotesCtrl  = TextEditingController();

  // ── Focus nodes ───────────────────────────────
  final _chiefComplaintFocus = FocusNode();
  final _vitalBpFocus        = FocusNode();
  final _vitalPulseFocus     = FocusNode();
  final _vitalRrFocus        = FocusNode();
  final _vitalTempFocus      = FocusNode();
  final _vitalSpo2Focus      = FocusNode();
  final _vitalGcsFocus       = FocusNode();
  final _symptomsFocus       = FocusNode();
  final _mechanismFocus      = FocusNode();
  final _treatmentFocus      = FocusNode();
  final _medicationsFocus    = FocusNode();
  final _ivAccessFocus       = FocusNode();
  final _diagnosisFocus      = FocusNode();
  final _handoverNotesFocus  = FocusNode();
  // ── Dropdowns ─────────────────────────────────
  int _consciousnessIdx = 0; // Alert
  int _severityIdx      = 2; // Moderate
  int _transportIdx     = 0; // Ambulance

  // ── Checkboxes ────────────────────────────────
  bool _cprPerformed      = false;
  bool _oxygenGiven       = false;
  bool _defibrillatorUsed = false;
  bool _splintApplied     = false;
  bool _woundDressed      = false;
  bool _ivEstablished     = false;

  bool _isSaving = false;
  String? _selectedHospital;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800))..forward();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    for (final c in [
      _chiefComplaintCtrl, _vitalBpCtrl, _vitalPulseCtrl, _vitalRrCtrl,
      _vitalTempCtrl, _vitalSpo2Ctrl, _vitalGcsCtrl, _symptomsCtrl,
      _mechanismCtrl, _treatmentCtrl, _medicationsCtrl, _ivAccessCtrl,
      _diagnosisCtrl, _handoverNotesCtrl,
    ]) { c.dispose(); }
    for (final f in [
      _chiefComplaintFocus, _vitalBpFocus, _vitalPulseFocus, _vitalRrFocus,
      _vitalTempFocus, _vitalSpo2Focus, _vitalGcsFocus, _symptomsFocus,
      _mechanismFocus, _treatmentFocus, _medicationsFocus, _ivAccessFocus,
      _diagnosisFocus, _handoverNotesFocus,
    ]) { f.dispose(); }
    super.dispose();
  }

  Future<void> _onSave() async {
    if (_chiefComplaintCtrl.text.trim().isEmpty) {
      _showSnack(context.s.diagChiefRequired, _C.red);
      return;
    }
    if (_diagnosisCtrl.text.trim().isEmpty) {
      _showSnack(context.s.diagDiagRequired, _C.red);
      return;
    }
    // Show hospital picker before saving
    _showHospitalPicker();
  }


 Future<void> sendEmail() async {
  

  final url = Uri.parse("https://salameh-apk-production-b807.up.railway.app/send-report-email");

  final body = {
  "hospital_name": _selectedHospital, // أضف هذا السطر
    "hospital_email": hospitalEmails[_selectedHospital] ?? "medicalSystemJo@gmail.com", // وهذا أيضاً  
  "name": widget.patient.name,
  "gender": widget.patient.gender,
  "nationality": widget.patient.nationality,
  "national_id": widget.patient.nationalId,
  "dob": widget.patient.birthdate,            // أضف هذا (تاريخ الميلاد)
  "emergency_contact": widget.patient.emergencyContact,

  "blood_type": widget.patient.bloodType ?? "",
  "allergies": widget.patient.allergies ?? "",
  "chronic_diseases": widget.patient.chronicDiseases ?? "",
  "malignant_history":widget.patient.malignantHistory?? "",

  
  "chief_complaint": _chiefComplaintCtrl.text,
  "symptoms": _symptomsCtrl.text,
  "mechanism": _mechanismCtrl.text,
  "diagnosis": _diagnosisCtrl.text,

  "bp": _vitalBpCtrl.text,
  "pulse": _vitalPulseCtrl.text,
  "rr": _vitalRrCtrl.text,
  "temp": _vitalTempCtrl.text,
  "spo2": _vitalSpo2Ctrl.text,
  "gcs": _vitalGcsCtrl.text,

  "severity": _severityIdx,
  "consciousness_idx": _consciousnessIdx,

  "medications": _medicationsCtrl.text,
  "iv_access": _ivAccessCtrl.text,
  "treatment": _treatmentCtrl.text,
  "notes": _handoverNotesCtrl.text,

  "doctor_name": widget.doctorName,
  "cpr_performed": _cprPerformed,
  "oxygen_given": _oxygenGiven,
  "defibrillator_used": _defibrillatorUsed,
  "iv_established": _ivEstablished,
  "splint_applied": _splintApplied,
  "wound_dressed": _woundDressed,

  };
  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(body),
  );

  if (response.statusCode != 200) {
    throw Exception("Failed to send email");
  }
}
  void _showHospitalPicker() {
    String? tempSelected = _selectedHospital;
    _Gov? tempGov;
    // Pre-select governorate if hospital already chosen
    if (tempSelected != null) {
      for (final g in _governorates) {
        if (g.hospitals.any((h) => h['name'] == tempSelected)) {
          tempGov = g;
          break;
        }
      }
    }
  final isAr = context.isArabic;
  final searchCtrl = TextEditingController();

    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: .75,
          minChildSize: .5,
          maxChildSize: .92,
          expand: false,
          builder: (ctx, scrollCtrl) {
            // ── Step 1: Governorate list ──────────
            Widget govList() {
              final query = searchCtrl.text.trim().toLowerCase();

              // If query matches any hospital name → show hospitals directly
              final directHospMatches = query.isEmpty ? <Map<String,String>>[] :
                _governorates.expand((g) => g.hospitals.where((h) =>
                    (h['name'] ?? '').toLowerCase().contains(query) ||
                    (h['nameAr'] ?? '').contains(query))).toList();

              // Governorate filter (for when no direct hospital match OR query empty)
              final filteredGovs = query.isEmpty
                  ? _governorates
                  : _governorates.where((g) =>
                      g.name.toLowerCase().contains(query) ||
                      g.nameAr.contains(query)).toList();

              final showDirect = directHospMatches.isNotEmpty;

              return Column(children: [
              _sheetHandle(),
              _sheetHeader(
                icon: Icons.map_outlined,
                title: isAr ? context.s.diagSelectGov : context.s.diagSelectGovEn,
                subtitle: isAr
                    ? '${_governorates.length} ${context.s.diagGovInJordan}'
                    : '${_governorates.length} governorates in Jordan',
              ),
              // ── Unified search bar ──
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: _C.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _C.fieldBorder)),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: (_) => setSheetState(() {}),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 13, color: _C.navy),
                    decoration: InputDecoration(
                      hintText: isAr
                          ? 'ابحث عن مستشفى أو محافظة...'
                          : 'Search hospital or governorate...',
                      hintStyle: TextStyle(
                          color: _C.steel.withOpacity( .50), fontSize: 13),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 10, right: 6),
                        child: Icon(Icons.search_rounded, size: 17, color: _C.steel)),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      suffixIcon: searchCtrl.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () { searchCtrl.clear(); setSheetState(() {}); },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Icon(Icons.close_rounded,
                                    size: 16, color: _C.steel)))
                          : null,
                      suffixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              if (showDirect) Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Row(children: [
                  Icon(Icons.local_hospital_outlined, size: 13, color: _C.accent),
                  const SizedBox(width: 5),
                  Text(
                    isAr
                        ? '${directHospMatches.length} مستشفى مطابق'
                        : '${directHospMatches.length} hospital${directHospMatches.length > 1 ? "s" : ""} found',
                    style: TextStyle(color: _C.accent,
                        fontSize: 11, fontWeight: FontWeight.w600)),
                ]),
              ),
              Divider(color: _C.fieldBorder, height: 14),
              // ── Results ──
              Expanded(child: () {
                // No results at all
                if (query.isNotEmpty && directHospMatches.isEmpty && filteredGovs.isEmpty) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.search_off_rounded,
                        size: 36, color: _C.steel.withOpacity( .30)),
                    const SizedBox(height: 8),
                    Text(isAr ? 'لا توجد نتائج' : 'No results found',
                        style: TextStyle(color: _C.steel, fontSize: 13)),
                  ]));
                }
                // Direct hospital results
                if (showDirect) {
                  return ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    itemCount: directHospMatches.length,
                    itemBuilder: (_, i) {
                      final h = directHospMatches[i];
                      final isSelected = tempSelected == h['name'];
                      return GestureDetector(
                        onTap: () => setSheetState(() => tempSelected = h['name']),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected ? _C.accentLight : _C.fieldBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? _C.accent.withOpacity( .50)
                                  : _C.fieldBorder,
                              width: isSelected ? 1.5 : 1.0)),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _C.accent.withOpacity( .15)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? _C.accent.withOpacity( .30)
                                      : _C.fieldBorder)),
                              child: Icon(
                                isSelected
                                    ? Icons.check_circle_rounded
                                    : Icons.local_hospital_outlined,
                                size: 18,
                                color: isSelected ? _C.accent : _C.steel)),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                              Text(
                                isAr ? (h['nameAr'] ?? h['name']!) : h['name']!,
                                style: TextStyle(
                                  color: isSelected ? _C.accent : _C.navy,
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Row(children: [
                                Icon(Icons.location_on_outlined,
                                    size: 11, color: _C.steel),
                                const SizedBox(width: 3),
                                Text(
                                  isAr ? (h['areaAr'] ?? h['area']!) : h['area']!,
                                  style: TextStyle(color: _C.steel, fontSize: 11)),
                              ]),
                            ])),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _C.accent,
                                  borderRadius: BorderRadius.circular(8)),
                                child: Text(
                                  isAr ? context.s.diagSelected : context.s.diagSelectedEn,
                                  style: const TextStyle(color: Colors.white,
                                      fontSize: 10, fontWeight: FontWeight.w700))),
                          ])),
                        ),
                      );
                    },
                  );
                }
                // Governorate list (default or filtered by gov name)
                return ListView.builder(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  itemCount: filteredGovs.length,
                  itemBuilder: (_, i) {
                    final g = filteredGovs[i];
                    return GestureDetector(
                      onTap: () { searchCtrl.clear(); setSheetState(() => tempGov = g); },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _C.fieldBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _C.fieldBorder)),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: _C.accentLight,
                              borderRadius: BorderRadius.circular(12)),
                            alignment: Alignment.center,
                            child: Text(g.icon,
                                style: const TextStyle(fontSize: 20))),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            Text(isAr ? g.nameAr : g.name,
                                style: TextStyle(color: _C.navy,
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(
                              isAr
                                  ? '${g.hospitals.length} ${context.s.diagHospitalsCount}'
                                  : '${g.hospitals.length} hospital${g.hospitals.length > 1 ? "s" : ""}',
                              style: TextStyle(color: _C.steel, fontSize: 11)),
                          ])),
                          Icon(Icons.chevron_right_rounded,
                              size: 20, color: _C.steel),
                        ])),
                      ),
                    );
                  },
                );
              }()),
              // ── Confirm button (only when direct hospital selected) ──
              if (showDirect && tempSelected != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                  child: GestureDetector(
                   onTap: () async {
                      setState(() => _selectedHospital = tempSelected);
                      Navigator.pop(ctx); // إغلاق قائمة اختيار المستشفى
                      
                      setState(() => _isSaving = true);
                      
                      try {
                        // 1. استدعاء الدالة التي ترسل البيانات للخادم
                        await sendEmail(); 
                        
                        // 2. انتظار بسيط للمحاكاة (اختياري)
                        await Future.delayed(const Duration(milliseconds: 500));
                        
                        if (!mounted) return;
                        setState(() => _isSaving = false);
                        
                        // 3. إظهار شاشة النجاح
                        _showSuccessSheet();
                      } catch (e) {
                        if (!mounted) return;
                        setState(() => _isSaving = false);
                        // إظهار خطأ في حال فشل الاتصال بالخادم
                        _showSnack("فشل إرسال الإيميل: $e", _C.red);
                      }
                    },
                    child: Container(
                      width: double.infinity, height: 52,
                      decoration: BoxDecoration(
                        color: _C.accent,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(
                          color: _C.accent.withOpacity( .38),
                          blurRadius: 16, offset: const Offset(0, 6))]),
                      alignment: Alignment.center,
                      child: Builder(builder: (context) {
                        final sel = tempSelected!;
                        final name = isAr
                            ? (_governorates.expand((g) => g.hospitals)
                                .firstWhere((h) => h['name'] == sel,
                                    orElse: () => <String,String>{'nameAr': sel})['nameAr'] ?? sel)
                            : sel;
                        return Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          const Icon(Icons.send_rounded,
                              size: 18, color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(child: Text(
                            '${isAr ? context.s.diagSendTo : context.s.diagSendToEn} $name',
                            style: const TextStyle(color: Colors.white,
                                fontSize: 13, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis)),
                        ]);
                      }),
                    ),
                  ),
                ),
            ]);
            } // end govList

            // ── Step 2: Hospital list ─────────────
            Widget hospList(_Gov gov) {
              final query = searchCtrl.text.trim().toLowerCase();
              final filtered = query.isEmpty
                  ? gov.hospitals
                  : gov.hospitals.where((h) =>
                      (h['name'] ?? '').toLowerCase().contains(query) ||
                      (h['nameAr'] ?? '').contains(query) ||
                      (h['area'] ?? '').toLowerCase().contains(query) ||
                      (h['areaAr'] ?? '').contains(query)).toList();

              return Column(children: [
              _sheetHandle(),
              _sheetHeader(
                icon: Icons.local_hospital_outlined,
                title: isAr ? gov.nameAr : gov.name,
                subtitle: isAr
                    ? '${gov.hospitals.length} ${context.s.diagHospitalsCount}'
                    : '${gov.hospitals.length} hospital${gov.hospitals.length > 1 ? "s" : ""}',
                leading: GestureDetector(
                  onTap: () {
                    searchCtrl.clear();
                    setSheetState(() { tempGov = null; tempSelected = null; });
                  },
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: _C.fieldBg,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: _C.fieldBorder)),
                    child: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 13, color: _C.navyMid)),
                ),
              ),
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: _C.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _C.fieldBorder)),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: (_) => setSheetState(() {}),
                    textDirection: TextDirection.ltr,
                    style: TextStyle(fontSize: 13, color: _C.navy),
                    decoration: InputDecoration(
                      hintText: isAr ? 'ابحث عن مستشفى...' : 'Search hospital...',
                      hintStyle: TextStyle(
                          color: _C.steel.withOpacity( .50), fontSize: 13),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 10, right: 6),
                        child: Icon(Icons.search_rounded,
                            size: 17, color: _C.steel)),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      suffixIcon: searchCtrl.text.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                searchCtrl.clear();
                                setSheetState(() {});
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Icon(Icons.close_rounded,
                                    size: 16, color: _C.steel)))
                          : null,
                      suffixIconConstraints:
                          const BoxConstraints(minWidth: 0, minHeight: 0),
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              Divider(color: _C.fieldBorder, height: 14),
              Expanded(child: filtered.isEmpty
                  ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.search_off_rounded,
                          size: 36, color: _C.steel.withOpacity( .30)),
                      const SizedBox(height: 8),
                      Text(isAr ? 'لا توجد نتائج' : 'No results found',
                          style: TextStyle(color: _C.steel, fontSize: 13)),
                    ]))
                  : ListView.builder(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  final h = filtered[i];
                  final isSelected = tempSelected == h['name'];
                  return GestureDetector(
                    onTap: () => setSheetState(() => tempSelected = h['name']),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected ? _C.accentLight : _C.fieldBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? _C.accent.withOpacity( .50)
                              : _C.fieldBorder,
                          width: isSelected ? 1.5 : 1.0)),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _C.accent.withOpacity( .15)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? _C.accent.withOpacity( .30)
                                  : _C.fieldBorder)),
                          child: Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.local_hospital_outlined,
                            size: 18,
                            color: isSelected ? _C.accent : _C.steel)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                          Text(
                            isAr ? (h['nameAr'] ?? h['name']!) : h['name']!,
                            style: TextStyle(
                              color: isSelected ? _C.accent : _C.navy,
                              fontSize: 13, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Row(children: [
                            Icon(Icons.location_on_outlined,
                                size: 11, color: _C.steel),
                            const SizedBox(width: 3),
                            Text(
                              isAr ? (h['areaAr'] ?? h['area']!) : h['area']!,
                              style: TextStyle(color: _C.steel, fontSize: 11)),
                          ]),
                        ])),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _C.accent,
                              borderRadius: BorderRadius.circular(8)),
                            child: Text(
                              isAr ? context.s.diagSelected : context.s.diagSelectedEn,
                              style: const TextStyle(color: Colors.white,
                                  fontSize: 10, fontWeight: FontWeight.w700))),
                      ])),
                    ),
                  );
                },
              )),  // close ListView.builder + Expanded
              // Confirm button
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                child: GestureDetector(
                  onTap: tempSelected == null ? null : () async {
                    setState(() => _selectedHospital = tempSelected);
                    Navigator.pop(ctx);
                    setState(() => _isSaving = true);
                    try {
                      // 1. استدعاء دالة الإرسال
                      await sendEmail(); 
                      
                      if (!mounted) return;
                      setState(() => _isSaving = false);
                      
                      // 2. إظهار شاشة النجاح
                      _showSuccessSheet();
                    } catch (e) {
                      if (!mounted) return;
                      setState(() => _isSaving = false);
                      // إظهار تنبيه في حال الفشل
                      _showSnack("فشل إرسال الإيميل: $e", _C.red);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity, height: 52,
                    decoration: BoxDecoration(
                      color: tempSelected == null ? _C.fieldBg : _C.accent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: tempSelected == null ? [] : [BoxShadow(
                        color: _C.accent.withOpacity( .38),
                        blurRadius: 16, offset: const Offset(0, 6))]),
                    alignment: Alignment.center,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                      Icon(Icons.send_rounded, size: 18,
                          color: tempSelected == null ? _C.steel : Colors.white),
                      const SizedBox(width: 8),
                      Flexible(child: Builder(builder: (context) {
                          final sel = tempSelected;
                          if (sel == null) {
                            return Text(
                              isAr ? context.s.diagSelectContinue : context.s.diagSelectContinueEn,
                              style: TextStyle(color: _C.steel, fontSize: 13, fontWeight: FontWeight.w700),
                              overflow: TextOverflow.ellipsis);
                          }
                          final hospDisplayName = isAr
                              ? (gov.hospitals.firstWhere(
                                  (h) => h['name'] == sel,
                                  orElse: () => <String,String>{'nameAr': sel},
                                )['nameAr'] ?? sel)
                              : sel;
                          return Text(
                            '${isAr ? context.s.diagSendTo : context.s.diagSendToEn} $hospDisplayName',
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis);
                        })),
                    ]),
                  ),
                ),
              ),
            ]);
            } // end hospList

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              child: tempGov == null ? govList() : hospList(tempGov!),
            );
          },
        ),
      ),
    );
  }
  Widget _sheetHandle() => Container(
    width: 40, height: 4,
    margin: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      color: _C.fieldBorder, borderRadius: BorderRadius.circular(2)));
   Widget _sheetHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? leading,
  }) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 20, 12),
      child: Row(children: [
        if (leading != null) ...[leading, const SizedBox(width: 10)],
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: _C.accentLight, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: _C.accent)),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(title, style: TextStyle(color: _C.navy,
              fontSize: 15, fontWeight: FontWeight.w800)),
          Text(subtitle, style: TextStyle(color: _C.steel, fontSize: 11)),
        ])),
      ]),
      ),
    );
  }
 
  void _showSnack(String msg, Color color) {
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
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
                color: _C.greenBg, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 32, color: _C.green),
          ),
          const SizedBox(height: 16),
          Text(context.s.diagSavedTitle, style: TextStyle(
              color: _C.navy, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
'${context.s.diagSentMsg1} ${widget.patient.name} ${context.s.diagSentMsg2} ${_selectedHospital ?? "the hospital"} ${context.s.diagSentMsg3}',
            textAlign: TextAlign.center,
            style: TextStyle(color: _C.steel, fontSize: 13, height: 1.5),
          ),
          if (_selectedHospital != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _C.accentLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _C.accent.withOpacity( .30))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.local_hospital_outlined, size: 14, color: _C.accent),
                const SizedBox(width: 6),
                Text(
                  context.isArabic
                    ? () {
                        for (final g in _governorates) {
                          for (final h in g.hospitals) {
                            if (h['name'] == _selectedHospital) {
                              return h['nameAr'] ?? _selectedHospital!;
                            }
                          }
                        }
                        return _selectedHospital!;
                      }()
                    : _selectedHospital!,
                  style: TextStyle(
                    color: _C.accent, fontSize: 13,
                    fontWeight: FontWeight.w700)),
              ]),
            ),
          ],
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Container(
              width: double.infinity, height: 52,
              decoration: BoxDecoration(
                color: _C.accent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(
                  color: _C.accent.withOpacity( .38),
                  blurRadius: 16, offset: const Offset(0, 6))],
              ),
              alignment: Alignment.center,
              child: Text(context.s.diagBackBtn,
                  style: TextStyle(color: Colors.white,
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(
          child: Column(children: [
            _buildNav(),
            Expanded(child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
              child: FadeTransition(
                opacity: CurvedAnimation(
                    parent: _enterCtrl,
                    curve: const Interval(.1, .7, curve: Curves.easeOut)),
                child: Column(children: [
                  _buildPatientSummary(),
                  const SizedBox(height: 14),
                  _buildCard(
                    icon: Icons.report_problem_outlined,
                    iconColor: _C.red,
                    title: context.s.diagChiefTitle,
                    child: Column(children: [
                      _field(
                        label: context.s.diagChiefLabel,
                        hint: context.s.diagChiefHint,
                        ctrl: _chiefComplaintCtrl,
                        focus: _chiefComplaintFocus,
                        icon: Icons.emergency_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      _dropdownIdx(
                        label: context.s.diagSeverityLabel,
                        selectedIdx: _severityIdx,
                        items: context.s.diagSeverityItems,
                        colors: [_C.red, _C.red, _C.amber, _C.green],
                        onChanged: (i) => setState(() => _severityIdx = i),
                        icon: Icons.monitor_heart_outlined,
                      ),
                      const SizedBox(height: 14),
                      _dropdownIdx(
                        label: context.s.diagConsciousLabel,
                        selectedIdx: _consciousnessIdx,
                        items: context.s.diagConsciousItems,
                        colors: [_C.green, _C.amber, _C.amber, _C.red],
                        onChanged: (i) => setState(() => _consciousnessIdx = i),
                        icon: Icons.psychology_outlined,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  _buildCard(
                    icon: Icons.monitor_heart_outlined,
                    iconColor: _C.accent,
                    title: context.s.diagVitalsTitle,
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: _field(
                          label: context.s.diagBpLabel,
                          hint: '120/80 mmHg',
                          ctrl: _vitalBpCtrl,
                          focus: _vitalBpFocus,
                          icon: Icons.favorite_outline_rounded,
                          keyboardType: TextInputType.text,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _field(
                          label: context.s.diagPulseLabel,
                          hint: '72 bpm',
                          ctrl: _vitalPulseCtrl,
                          focus: _vitalPulseFocus,
                          icon: Icons.graphic_eq_rounded,
                          keyboardType: TextInputType.number,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _field(
                          label: context.s.diagRrLabel,
                          hint: '16 /min',
                          ctrl: _vitalRrCtrl,
                          focus: _vitalRrFocus,
                          icon: Icons.air_outlined,
                          keyboardType: TextInputType.number,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _field(
                          label: context.s.diagTempLabel,
                          hint: '37.0 °C',
                          ctrl: _vitalTempCtrl,
                          focus: _vitalTempFocus,
                          icon: Icons.thermostat_outlined,
                          keyboardType: TextInputType.number,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _field(
                          label: context.s.diagSpo2Label,
                          hint: '98%',
                          ctrl: _vitalSpo2Ctrl,
                          focus: _vitalSpo2Focus,
                          icon: Icons.water_drop_outlined,
                          keyboardType: TextInputType.number,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _field(
                          label: context.s.diagGcsLabel,
                          hint: '15 / 15',
                          ctrl: _vitalGcsCtrl,
                          focus: _vitalGcsFocus,
                          icon: Icons.bar_chart_rounded,
                          keyboardType: TextInputType.text,
                        )),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  _buildCard(
                    icon: Icons.medical_information_outlined,
                    iconColor: _C.navyMid,
                    title: context.s.diagClinicalTitle,
                    child: Column(children: [
                      _field(
                        label: context.s.diagSymptomsLabel,
                        hint: context.s.diagSymptomsHint,
                        ctrl: _symptomsCtrl,
                        focus: _symptomsFocus,
                        icon: Icons.notes_rounded,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        label: context.s.diagMechanismLabel,
                        hint: context.s.diagMechanismHint,
                        ctrl: _mechanismCtrl,
                        focus: _mechanismFocus,
                        icon: Icons.warning_amber_rounded,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        label: context.s.diagPrelimLabel,
                        hint: context.s.diagPrelimHint,
                        ctrl: _diagnosisCtrl,
                        focus: _diagnosisFocus,
                        icon: Icons.biotech_outlined,
                        maxLines: 2,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  _buildCard(
                    icon: Icons.health_and_safety_outlined,
                    iconColor: _C.green,
                    title: context.s.diagTreatTitle,
                    child: Column(children: [
                      // Checkbox actions
                      _sectionLabel(context.s.diagInterventions),
                      const SizedBox(height: 8),
                      _checkRow(Icons.favorite_outlined, context.s.diagCpr,
                          _cprPerformed, _C.red,
                          (v) => setState(() => _cprPerformed = v!)),
                      _checkRow(Icons.air_outlined, context.s.diagOxygen,
                          _oxygenGiven, _C.blue,
                          (v) => setState(() => _oxygenGiven = v!)),
                      _checkRow(Icons.electric_bolt_outlined, context.s.diagDefibrillator,
                          _defibrillatorUsed, _C.amber,
                          (v) => setState(() => _defibrillatorUsed = v!)),
                      _checkRow(Icons.vaccines_outlined, context.s.diagIvAccess,
                          _ivEstablished, _C.green,
                          (v) => setState(() => _ivEstablished = v!)),
                      _checkRow(Icons.accessibility_outlined, context.s.diagSplint,
                          _splintApplied, _C.navyMid,
                          (v) => setState(() => _splintApplied = v!)),
                      _checkRow(Icons.healing_outlined, context.s.diagWound,
                          _woundDressed, _C.navyMid,
                          (v) => setState(() => _woundDressed = v!)),
                      const SizedBox(height: 14),
                      _field(
                        label: context.s.diagMedsLabel,
                        hint: context.s.diagMedsHint,
                        ctrl: _medicationsCtrl,
                        focus: _medicationsFocus,
                        icon: Icons.medication_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        label: context.s.diagIvLabel,
                        hint: context.s.diagIvHint,
                        ctrl: _ivAccessCtrl,
                        focus: _ivAccessFocus,
                        icon: Icons.invert_colors_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        label: context.s.diagRespLabel,
                        hint: context.s.diagRespHint,
                        ctrl: _treatmentCtrl,
                        focus: _treatmentFocus,
                        icon: Icons.trending_up_rounded,
                        maxLines: 2,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  _buildCard(
                    icon: Icons.local_hospital_outlined,
                    iconColor: _C.navyMid,
                    title: context.s.diagHandoverTitle,
                    child: Column(children: [
                      _dropdownIdx(
                        label: context.s.diagTransportLabel,
                        selectedIdx: _transportIdx,
                        items: context.s.diagTransportItems,
                        colors: [_C.accent, _C.red, _C.navyMid, _C.green],
                        onChanged: (i) => setState(() => _transportIdx = i),
                        icon: Icons.local_shipping_outlined,
                      ),
                      const SizedBox(height: 14),
                      _field(
                        label: context.s.diagHandoverLabel,
                        hint:
                            context.s.diagHandoverHint,
                        ctrl: _handoverNotesCtrl,
                        focus: _handoverNotesFocus,
                        icon: Icons.transfer_within_a_station_outlined,
                        maxLines: 4,
                      ),
                      // Allergy reminder banner
                      if (_hasAllergy()) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _C.redBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _C.redBorder),
                          ),
                          child: Row(children: [
                            Icon(Icons.warning_rounded,
                                size: 18, color: _C.red),
                            const SizedBox(width: 10),
                            Expanded(child: Text(
                              '${context.s.diagAllergyReminder} ${widget.patient.allergies}. ${context.s.diagAllergyNote}',
                              style: TextStyle(
                                color: _C.red, fontSize: 12,
                                fontWeight: FontWeight.w700, height: 1.4),
                            )),
                          ]),
                        ),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 22),
                  // Save button
                  GestureDetector(
                    onTap: _isSaving ? null : _onSave,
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _isSaving
                            ? const SizedBox(
                                key: ValueKey('loading'),
                                width: 22, height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation(
                                      Colors.white)),
                              )
                            : Row(
                                key: const ValueKey('btn'),
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                      Icons.send_rounded,
                                      color: Colors.white, size: 20),
                                  const SizedBox(width: 10),
                                  Text(context.s.diagSendBtn,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      )),
                                ],
                              ),
                      ),
                    ),
                  ),
                ]),
              ),
            )),
          ]),
        ),
      ]),
    );
  }

  bool _hasAllergy() {
    final a = widget.patient.allergies;
    return a != null && a.isNotEmpty && a.toLowerCase() != 'none';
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
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .08),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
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
              color: _C.accent.withOpacity( .30),
              blurRadius: 8, offset: const Offset(0, 3))],
          ),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900, fontSize: 17,
          )),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.s.diagPageTitle, style: TextStyle(
              color: _C.navy, fontWeight: FontWeight.w800, fontSize: 15)),
            Text(widget.patient.name, style: TextStyle(
              color: _C.steel, fontSize: 11, fontWeight: FontWeight.w500)),
          ],
        )),
        // Timestamp
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _C.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _C.fieldBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.access_time_rounded, size: 12, color: _C.steel),
            const SizedBox(width: 5),
            Text(
              '${DateTime.now().hour.toString().padLeft(2,'0')}:'
              '${DateTime.now().minute.toString().padLeft(2,'0')}',
              style: TextStyle(
                color: _C.navyMid, fontSize: 11,
                fontWeight: FontWeight.w700),
            ),
          ]),
        ),
      ]),
    );
  }

  // ─── Patient summary strip ────────────────────
  Widget _buildPatientSummary() {
    final p = widget.patient;
    final hasAllergy = _hasAllergy();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: hasAllergy
              ? [const Color(0xFF7F1D1D), const Color(0xFF991B1B)]
              : [const Color(0xFF1A3A5C), const Color(0xFF2D5480)]),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(
          color: (hasAllergy ? _C.red : _C.navy).withOpacity( .28),
          blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Row(children: [
        // Avatar
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity( .15),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
                color: Colors.white.withOpacity( .25), width: 1.5)),
          alignment: Alignment.center,
          child: Text(
            p.name.isNotEmpty ? p.name[0].toUpperCase() : 'P',
            style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.w900, fontSize: 20)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(p.name, style: const TextStyle(
              color: Colors.white, fontSize: 15,
              fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('ID: ${p.nationalId}', style: TextStyle(
              color: Colors.white.withOpacity( .65), fontSize: 12)),
          if (hasAllergy) ...[
            const SizedBox(height: 4),
            Row(children: [
              Icon(Icons.warning_rounded, size: 11, color: Colors.red[200]),
              const SizedBox(width: 4),
              Text('Allergic to ${p.allergies}',
                  style: TextStyle(color: Colors.red[200],
                      fontSize: 11, fontWeight: FontWeight.w700)),
            ]),
          ],
        ])),
        // Blood type
        if (p.bloodType != null && p.bloodType!.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity( .15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: Colors.white.withOpacity( .20))),
            child: Column(children: [
              Icon(Icons.bloodtype_outlined,
                  size: 14, color: Colors.white.withOpacity( .80)),
              const SizedBox(height: 2),
              Text(p.bloodType!, style: const TextStyle(
                  color: Colors.white, fontSize: 14,
                  fontWeight: FontWeight.w900)),
            ]),
          ),
      ]),
    );
  }

  // ─── Card wrapper ─────────────────────────────
  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .07),
          blurRadius: 14, offset: const Offset(0, 5),
        )],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: _C.fieldBg.withOpacity( .55),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20))),
          child: Row(children: [
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(
                color: iconColor.withOpacity( .12),
                borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, size: 15, color: iconColor),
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

  // ─── Section label ────────────────────────────
  Widget _sectionLabel(String label) {
    return Text(label, style: TextStyle(
      fontSize: 10, fontWeight: FontWeight.w700,
      color: _C.steel, letterSpacing: 1.3,
    ));
  }

  // ─── Checkbox row ─────────────────────────────
  Widget _checkRow(IconData icon, String label, bool value,
      Color color, ValueChanged<bool?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: value ? color.withOpacity( .08) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: value ? color.withOpacity( .35) : _C.fieldBorder,
            ),
          ),
          child: Row(children: [
            Icon(icon, size: 16, color: value ? color : _C.steel),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: TextStyle(
              color: value ? color : _C.navyMid,
              fontSize: 13,
              fontWeight: value ? FontWeight.w700 : FontWeight.w500,
            ))),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20, height: 20,
              decoration: BoxDecoration(
                color: value ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: value ? color : _C.fieldBorder, width: 1.5),
              ),
              child: value
                  ? const Icon(Icons.check_rounded,
                      size: 13, color: Colors.white)
                  : null,
            ),
          ]),
        ),
      ),
    );
  }

  // ─── Text field ───────────────────────────────
  Widget _field({
    required String label,
    required String hint,
    required TextEditingController ctrl,
    required FocusNode focus,
    IconData? icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: _FocusNotifier(focus),
      builder: (context, isFocused, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(
            fontSize: 10, fontWeight: FontWeight.w700,
            color: isFocused ? _C.navyMid : _C.steel,
            letterSpacing: 1.2,
          )),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isFocused ? Colors.white : _C.fieldBg,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: isFocused ? _C.focusBorder : _C.fieldBorder,
                width: isFocused ? 1.5 : 1.0,
              ),
              boxShadow: isFocused ? [BoxShadow(
                color: _C.focusBorder.withOpacity( .12),
                blurRadius: 10, spreadRadius: 2,
              )] : [],
            ),
            child: TextField(
              controller: ctrl,
              focusNode: focus,
              maxLines: maxLines,
              keyboardType: keyboardType,
              style: TextStyle(
                  fontSize: 14, color: _C.navy,
                  fontWeight: FontWeight.w500),
              cursorColor: _C.focusBorder,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                    color: _C.steel.withOpacity( .45),
                    fontSize: 13),
                prefixIcon: icon != null
                    ? Padding(
                        padding: const EdgeInsets.only(left: 12, right: 8),
                        child: Icon(icon, size: 16,
                            color: isFocused
                                ? _C.focusBorder : _C.steel))
                    : null,
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 13, vertical: 12),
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
    required List<Color> colors,
    required ValueChanged<String?> onChanged,
    IconData? icon,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w700,
        color: _C.steel, letterSpacing: 1.2,
      )),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          prefixIcon: icon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Icon(icon, size: 16, color: _C.steel))
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 13, vertical: 12),
          filled: true,
          fillColor: _C.fieldBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.focusBorder, width: 1.5)),
        ),
        items: List.generate(items.length, (i) => DropdownMenuItem(
          value: items[i],
          child: Row(children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: colors[i], shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(items[i], style: TextStyle(fontSize: 14, color: _C.navy)),
          ]),
        )),
      ),
    ]);
  }

  // Index-based dropdown — survives language switch
  Widget _dropdownIdx({
    required String label,
    required int selectedIdx,
    required List<String> items,
    required ValueChanged<int> onChanged,
    List<Color>? colors,
    IconData? icon,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(
        fontSize: 10, fontWeight: FontWeight.w700,
        color: _C.steel, letterSpacing: 1.3,
      )),
      const SizedBox(height: 6),
      DropdownButtonFormField<int>(
        value: selectedIdx,
        onChanged: (i) { if (i != null) onChanged(i); },
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          prefixIcon: icon != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8),
                  child: Icon(icon, size: 16, color: _C.steel))
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 13, vertical: 12),
          filled: true,
          fillColor: _C.fieldBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.focusBorder, width: 1.5)),
        ),
        items: List.generate(items.length, (i) => DropdownMenuItem(
          value: i,
          child: Row(children: [
            if (colors != null) ...[
              Container(
                width: 8, height: 8,
                decoration: BoxDecoration(
                  color: colors[i], shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
            ],
            Text(items[i], style: TextStyle(fontSize: 14, color: _C.navy)),
          ]),
        )),
      ),
    ]);
  }
}