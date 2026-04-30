import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dart:math' as math;

import '../../../core/api_service.dart';
import 'face_id_page.dart';
import '../../../shared/app_language.dart';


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
  // static const greenBorder = Color(0xFFB2DFCC);
  static const red         = Color(0xFFE53E3E);
  static const redBg       = Color(0xFFFFF5F5);
  // static const redBorder   = Color(0xFFFEB2B2);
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
// Profile form model
// ─────────────────────────────────────────────
class ProfileData {
  final String? imageUrl;
  String name, email, mobile, nationalId, birthdate;
  String gender, nationality, bloodType;
  String chronicDiseases, allergies, malignantHistory;
  String emergencyContact, address, notes;
  bool isIdLocked;
  // للطفل فقط
  int? childId;

  ProfileData({
    this.imageUrl,
    this.name = '', this.email = '', this.mobile = '',
    this.nationalId = '', this.birthdate = '',
    this.gender = '', this.nationality = '', this.bloodType = '',
    this.chronicDiseases = '', this.allergies = '',
    this.malignantHistory = '', this.emergencyContact = '',
    this.address = '', this.notes = '',
    this.isIdLocked = false, this.childId,
  });

  ProfileData copyWith({
    String? imageUrl,
    String? name, String? email, String? mobile, String? nationalId,
    String? birthdate, String? gender, String? nationality, String? bloodType,
    String? chronicDiseases, String? allergies, String? malignantHistory,
    String? emergencyContact, String? address, String? notes,
    bool? isIdLocked, int? childId,
  }) => ProfileData(
    imageUrl: imageUrl ?? this.imageUrl,
    name: name ?? this.name, email: email ?? this.email,
    mobile: mobile ?? this.mobile, nationalId: nationalId ?? this.nationalId,
    birthdate: birthdate ?? this.birthdate, gender: gender ?? this.gender,
    nationality: nationality ?? this.nationality, bloodType: bloodType ?? this.bloodType,
    chronicDiseases: chronicDiseases ?? this.chronicDiseases,
    allergies: allergies ?? this.allergies,
    malignantHistory: malignantHistory ?? this.malignantHistory,
    emergencyContact: emergencyContact ?? this.emergencyContact,
    address: address ?? this.address, notes: notes ?? this.notes,
    isIdLocked: isIdLocked ?? this.isIdLocked, childId: childId ?? this.childId,
  );
}

// ─────────────────────────────────────────────
// View / Edit User Page
// ─────────────────────────────────────────────
class ViewEditUserPage extends StatefulWidget {
  final bool isChild;
  final ProfileData? initialData;

  const ViewEditUserPage({
    super.key, this.isChild = false, this.initialData,
  });

  @override
  State<ViewEditUserPage> createState() => _ViewEditUserPageState();
}

class _ViewEditUserPageState extends State<ViewEditUserPage>
    with SingleTickerProviderStateMixin {

  late final AnimationController _enterCtrl;
  late ProfileData _data;
  late ProfileData _editBuffer;
  bool _isEditing = false;
  bool _isSaving  = false;
  bool _isLoading = true;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _nationalIdCtrl;
  late final TextEditingController _birthdateCtrl;
  late final TextEditingController _nationalityCtrl;
  late final TextEditingController _emergencyCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _chronicCtrl;
  late final TextEditingController _allergyCtrl;
  late final TextEditingController _malignantCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800))..forward();

    _data = widget.initialData ?? ProfileData();
    _editBuffer = _data.copyWith();
    _initControllers(_data);

    // لو في initialData خليه يعرضها مباشرة، وإلا يجلب من الـ API
    if (widget.initialData != null) {
      setState(() => _isLoading = false);
    } else {
      _fetchProfile();
    }
  }

  void _initControllers(ProfileData d) {
    _nameCtrl        = TextEditingController(text: d.name);
    _mobileCtrl      = TextEditingController(text: d.mobile);
    _nationalIdCtrl  = TextEditingController(text: d.nationalId);
    _birthdateCtrl   = TextEditingController(text: d.birthdate);
    _nationalityCtrl = TextEditingController(text: d.nationality);
    _emergencyCtrl   = TextEditingController(text: d.emergencyContact);
    _addressCtrl     = TextEditingController(text: d.address);
    _chronicCtrl     = TextEditingController(text: d.chronicDiseases);
    _allergyCtrl     = TextEditingController(text: d.allergies);
    _malignantCtrl   = TextEditingController(text: d.malignantHistory);
    _notesCtrl       = TextEditingController(text: d.notes);
  }

  void _updateControllers(ProfileData d) {
    _nameCtrl.text        = d.name;
    _mobileCtrl.text      = d.mobile;
    _nationalIdCtrl.text  = d.nationalId;
    _birthdateCtrl.text   = d.birthdate;
    _nationalityCtrl.text = d.nationality;
    _emergencyCtrl.text   = d.emergencyContact;
    _addressCtrl.text     = d.address;
    _chronicCtrl.text     = d.chronicDiseases;
    _allergyCtrl.text     = d.allergies;
    _malignantCtrl.text   = d.malignantHistory;
    _notesCtrl.text       = d.notes;
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    for (final c in [_nameCtrl, _mobileCtrl, _nationalIdCtrl, _birthdateCtrl,
        _nationalityCtrl, _emergencyCtrl, _addressCtrl, _chronicCtrl,
        _allergyCtrl, _malignantCtrl, _notesCtrl]) { c.dispose(); }
    super.dispose();
  }

  // ── Fetch profile from API ─────────────────────────────────────────────────
  Future<void> _fetchProfile() async {
    try {
      final res = await ApiService.instance.get('/user/profile');
      final medProfile = res['medical_profile'] ?? {};
      final loaded = ProfileData(
        imageUrl: res['imageurl'],
        name: res['fullname'] ?? '',
        email: res['email'] ?? '',
        mobile: res['mobile'] ?? '',
        nationalId: res['nationalityid'] ?? '',
        birthdate: res['birthdate'] ?? '',
        gender: res['gender'] ?? '',
        nationality: res['nationality'] ?? '',
        bloodType: medProfile['bloodtype'] ?? '',
        chronicDiseases: medProfile['chronicdiseases'] ?? '',
        allergies: medProfile['allergies'] ?? '',
        malignantHistory: medProfile['malignanthistory'] ?? '',
        notes: medProfile['notes'] ?? '',
        emergencyContact: res['emergency_contact'] ?? res['emergencyphone'] ?? '',
        address: res['address'] ?? '',
        isIdLocked: (res['nationalityid'] ?? '').isNotEmpty,
      );
      if (mounted) {
        setState(() {
          _data = loaded;
          _editBuffer = loaded.copyWith();
          _isLoading = false;
        });
        _updateControllers(loaded);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _snack(e.message, _C.red);
      }
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      _snack('Full name is required.', _C.red); return;
    }
    if (_nationalIdCtrl.text.isNotEmpty && _nationalIdCtrl.text.length <  8) {
      _snack('The national number or passport number must be at least 8 digits', _C.red); return;
    }
    if (_emergencyCtrl.text.trim() == _mobileCtrl.text.trim() &&
        _emergencyCtrl.text.isNotEmpty) {
      _snack('Emergency contact must differ from your mobile.', _C.red); return;
    }

    setState(() => _isSaving = true);

    try {
      if (widget.isChild && _data.childId != null) {
        await ApiService.instance.put('/user/children/${_data.childId}', {
          'fullname': _nameCtrl.text.trim(),
          'emergencyphone': _emergencyCtrl.text.trim(),
          'gender': _editBuffer.gender,
          'nationality': _nationalityCtrl.text.trim(),
          'address': _addressCtrl.text.trim(),
          'bloodtype': _editBuffer.bloodType,
          'chronicdiseases': _chronicCtrl.text.trim(),
          'allergies': _allergyCtrl.text.trim(),
          'malignanthistory': _malignantCtrl.text.trim(),
          'notes': _notesCtrl.text.trim(),
        });
      } else {
        await ApiService.instance.put('/user/profile', {
          'fullname': _nameCtrl.text.trim(),
          'mobile': _mobileCtrl.text.trim(),
          if (!_data.isIdLocked && _nationalIdCtrl.text.isNotEmpty)
            'nationalityid': _nationalIdCtrl.text.trim(),
          'gender': _editBuffer.gender,
          'nationality': _nationalityCtrl.text.trim(),
          'address': _addressCtrl.text.trim(),
          'emergency_contact': _emergencyCtrl.text.trim(),
        });

        // ── تحديث الملف الطبي ─────────────────────
        await ApiService.instance.put('/user/medical-profile', {
          'bloodtype': _editBuffer.bloodType,
          'chronicdiseases': _chronicCtrl.text.trim(),
          'allergies': _allergyCtrl.text.trim(),
          'malignanthistory': _malignantCtrl.text.trim(),
          'notes': _notesCtrl.text.trim(),
        });
      }

      final updated = _data.copyWith(
        name: _nameCtrl.text.trim(),
        mobile: _mobileCtrl.text.trim(),
        nationalId: _nationalIdCtrl.text.trim(),
        birthdate: _birthdateCtrl.text.trim(),
        nationality: _nationalityCtrl.text.trim(),
        gender: _editBuffer.gender,
        bloodType: _editBuffer.bloodType,
        emergencyContact: _emergencyCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        chronicDiseases: _chronicCtrl.text.trim(),
        allergies: _allergyCtrl.text.trim(),
        malignantHistory: _malignantCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        isIdLocked: _nationalIdCtrl.text.length  >= 8 ? true : _data.isIdLocked,
      );

      setState(() {
        _data = updated;
        _editBuffer = updated.copyWith();
        _isSaving = false;
        _isEditing = false;
      });

      _showSuccessSheet();

    } on ApiException catch (e) {
      setState(() => _isSaving = false);
      _snack(e.message, _C.red);
    }
  }

  Future<void> _deleteChild() async {
    if (_data.childId == null) return;
    try {
      await ApiService.instance.delete('/user/children/${_data.childId}');
      if (mounted) Navigator.pop(context, true); // true = تم الحذف
    } on ApiException catch (e) {
      _snack(e.message, _C.red);
    }
  }

  String _age(String birthdate) {
    if (birthdate.isEmpty) return 'N/A';
    try {
      final b = DateTime.parse(birthdate);
      final t = DateTime.now();
      int age = t.year - b.year;
      if (t.month < b.month || (t.month == b.month && t.day < b.day)) age--;
      return '$age';
    } catch (_) { return 'N/A'; }
  }

  void _startEditing() {
    _editBuffer = _data.copyWith();
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    _updateControllers(_data);
    _editBuffer = _data.copyWith();
    setState(() => _isEditing = false);
  }

  void _confirmDelete() {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width:40, height:4, margin:const EdgeInsets.only(bottom:18),
            decoration:BoxDecoration(color:_C.fieldBorder, borderRadius:BorderRadius.circular(2))),
          Container(width:56, height:56,
            decoration:BoxDecoration(color:_C.redBg, shape:BoxShape.circle),
            child:Icon(Icons.delete_forever_rounded, size:28, color:_C.red)),
          const SizedBox(height:14),
          Text('Delete Record?', style:TextStyle(color:_C.navy, fontSize:18, fontWeight:FontWeight.w800)),
          const SizedBox(height:8),
          Text("This will permanently remove ${_data.name}'s Face ID and medical records.",
            textAlign:TextAlign.center,
            style:TextStyle(color:_C.steel, fontSize:13, height:1.5)),
          const SizedBox(height:24),
          Row(children:[
            Expanded(child:GestureDetector(
              onTap:()=>Navigator.pop(ctx),
              child:Container(height:50,
                decoration:BoxDecoration(color:_C.fieldBg,
                  borderRadius:BorderRadius.circular(14),
                  border:Border.all(color:_C.fieldBorder)),
                alignment:Alignment.center,
                child:Text('Cancel', style:TextStyle(color:_C.navyMid, fontWeight:FontWeight.w600))))),
            const SizedBox(width:12),
            Expanded(child:GestureDetector(
              onTap:() { Navigator.pop(ctx); _deleteChild(); },
              child:Container(height:50,
                decoration:BoxDecoration(color:_C.red,
                  borderRadius:BorderRadius.circular(14),
                  boxShadow:[BoxShadow(color:_C.red.withOpacity(.30), blurRadius:12, offset:const Offset(0,4))]),
                alignment:Alignment.center,
                child:const Text('Yes, Delete', style:TextStyle(color:Colors.white, fontWeight:FontWeight.w700))))),
          ]),
          const SizedBox(height:8),
        ]),
      ),
    );
  }

  void _showSuccessSheet() {
    showModalBottomSheet(
      context: context, backgroundColor: Colors.transparent, isDismissible: false,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width:64, height:64,
            decoration:BoxDecoration(color:_C.greenBg, shape:BoxShape.circle),
            child:Icon(Icons.check_rounded, size:32, color:_C.green)),
          const SizedBox(height:16),
          Text('Information Secured!', style:TextStyle(color:_C.navy, fontSize:20, fontWeight:FontWeight.w800)),
          const SizedBox(height:8),
          Text('Your profile has been updated successfully.',
            textAlign:TextAlign.center, style:TextStyle(color:_C.steel, fontSize:13, height:1.5)),
          const SizedBox(height:28),
          GestureDetector(
            onTap:()=>Navigator.pop(ctx),
            child:Container(
              width:double.infinity, height:52,
              decoration:BoxDecoration(color:_C.accent,
                borderRadius:BorderRadius.circular(16),
                boxShadow:[BoxShadow(color:_C.accent.withOpacity(.38), blurRadius:16, offset:const Offset(0,6))]),
              alignment:Alignment.center,
              child:const Text('Done', style:TextStyle(color:Colors.white, fontSize:15, fontWeight:FontWeight.w700)))),
          const SizedBox(height:8),
        ]),
      ),
    );
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style:const TextStyle(color:Colors.white, fontWeight:FontWeight.w600)),
      backgroundColor: color, behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16), duration: const Duration(seconds: 3),
    ));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthdateCtrl.text.isNotEmpty
          ? DateTime.tryParse(_birthdateCtrl.text) ?? DateTime(1990)
          : DateTime(1990),
      firstDate: DateTime(1920), lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: _C.accent, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        final s = '${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}';
        _birthdateCtrl.text = s;
        _editBuffer = _editBuffer.copyWith(birthdate: s);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(child: Column(children: [
          _buildNav(),
          Expanded(child: _isLoading
            ? Center(child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(_C.accent)))
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
                child: FadeTransition(
                  opacity: CurvedAnimation(parent: _enterCtrl,
                      curve: const Interval(.1, .7, curve: Curves.easeOut)),
                  child: Column(children: [
                    _buildAvatarSection(),
                    const SizedBox(height: 14),
                    _buildCard(
                      icon: Icons.person_outline_rounded, iconColor: _C.accent,
                      title: context.s.myInformation,
                      child: Column(children: [
                        _field(context.s.nameLabel, _nameCtrl,
                            icon: Icons.badge_outlined, enabled: _isEditing),
                        const SizedBox(height: 12),
                        _field(context.s.nationalId, _nationalIdCtrl,
                            icon: Icons.fingerprint_rounded,
                            enabled: _isEditing && !_data.isIdLocked,
                            hint: 'Min 8 digits', locked: _data.isIdLocked,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ]),
                        const SizedBox(height: 12),
                        _field(context.s.emailLabel,
                            TextEditingController(text: _data.email),
                            icon: Icons.mail_outline_rounded,
                            enabled: false, locked: true),
                        const SizedBox(height: 12),
                        if (!widget.isChild) ...[
                          _field(context.s.mobile, _mobileCtrl,
                              icon: Icons.phone_outlined, enabled: _isEditing,
                              keyboardType: TextInputType.phone),
                          const SizedBox(height: 12),
                        ],
                        Row(children: [
                          Expanded(child: _datePicker()),
                          const SizedBox(width: 12),
                          Expanded(child: _dropdown(
                            label: 'GENDER',
                            value: _editBuffer.gender.isEmpty ? null : _editBuffer.gender,
                            items: const ['Male', 'Female'],
                            hint: 'Select', enabled: _isEditing,
                            onChanged: (v) => setState(() =>
                                _editBuffer = _editBuffer.copyWith(gender: v ?? '')),
                          )),
                        ]),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _field('NATIONALITY', _nationalityCtrl,
                              icon: Icons.public_outlined, enabled: _isEditing)),
                          const SizedBox(width: 12),
                          Expanded(child: _dropdown(
                            label: 'BLOOD TYPE',
                            value: _editBuffer.bloodType.isEmpty ? null : _editBuffer.bloodType,
                            items: const ['Unknown','A+','A-','B+','B-','O+','O-','AB+','AB-'],
                            hint: 'Unknown', enabled: _isEditing,
                            onChanged: (v) => setState(() =>
                                _editBuffer = _editBuffer.copyWith(bloodType: v ?? '')),
                          )),
                        ]),
                        const SizedBox(height: 12),
                        _field('HOME ADDRESS', _addressCtrl,
                            icon: Icons.location_on_outlined, enabled: _isEditing),
                        const SizedBox(height: 12),
                        _field('EMERGENCY CONTACT', _emergencyCtrl,
                            icon: Icons.contact_phone_outlined,
                            hint: 'Enter numbers only', enabled: _isEditing,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly, // هذا السطر اللي بيمنع أي شي غير الأرقام
                            ]),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    _buildCard(
                      icon: Icons.medical_information_outlined, iconColor: _C.red,
                      title: 'Medical Information',
                      child: Column(children: [
                        _textArea('CHRONIC DISEASES', _chronicCtrl,
                            icon: Icons.monitor_heart_outlined, enabled: _isEditing),
                        const SizedBox(height: 12),
                        _textArea('ALLERGIES', _allergyCtrl,
                            icon: Icons.warning_amber_rounded, enabled: _isEditing),
                        const SizedBox(height: 12),
                        _textArea('MALIGNANT DISEASES', _malignantCtrl,
                            icon: Icons.biotech_outlined, enabled: _isEditing),
                        const SizedBox(height: 12),
                        _textArea('NOTES (VISIBLE TO PARAMEDICS)', _notesCtrl,
                            icon: Icons.notes_rounded, enabled: _isEditing, maxLines: 3),
                      ]),
                    ),
                    const SizedBox(height: 20),
                    if (!_isEditing) ...[
                      _bigBtn(label: context.s.t('Edit Information', 'تعديل البيانات'),
                          icon: Icons.edit_outlined, color: _C.navy,
                          onTap: _startEditing),
                    ] else ...[
                      _bigBtn(
                        label: _isSaving ? 'Saving...' : 'Save All Changes',
                        icon: _isSaving ? Icons.hourglass_empty_rounded : Icons.check_rounded,
                        color: _C.accent, loading: _isSaving,
                        onTap: _isSaving ? null : _save,
                      ),
                      const SizedBox(height: 10),
                      _bigBtn(label: context.s.cancel,
                          icon: Icons.close_rounded, color: _C.navyMid,
                          outlined: true, onTap: _cancelEditing),
                      if (widget.isChild) ...[
                        const SizedBox(height: 10),
                        _bigBtn(label: 'Delete Record Permanently',
                            icon: Icons.delete_forever_rounded, color: _C.red,
                            onTap: _confirmDelete),
                      ],
                    ],
                  ]),
                ),
              )),
        ])),
      ]),
    );
  }

  Widget _buildNav() {
    return Container(
      height: 60, margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity(.08),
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
            Text(widget.isChild ? 'Dependent Profile' : 'Medical Profile',
                style: TextStyle(color: _C.navy, fontWeight: FontWeight.w800, fontSize: 14)),
            if (_data.name.isNotEmpty)
              Text(_data.name, style: TextStyle(color: _C.steel, fontSize: 11)),
          ],
        )),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _isEditing ? _C.accentLight : _C.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isEditing ? _C.accent.withOpacity(.35) : _C.fieldBorder)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(_isEditing ? Icons.edit_rounded : Icons.lock_outline_rounded,
                size: 12, color: _isEditing ? _C.accent : _C.steel),
            const SizedBox(width: 5),
            Text(_isEditing ? 'Editing' : 'Secured',
                style: TextStyle(color: _isEditing ? _C.accent : _C.steel,
                    fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildAvatarSection() {
    final age = _age(_data.birthdate);
    final hasAllergy = _data.allergies.isNotEmpty &&
        _data.allergies.toLowerCase() != 'none';

    final String? imageUrl = _data.imageUrl;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF1A3A5C), Color(0xFF2D5480)]),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(
          color: _C.navy.withOpacity(.28), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        GestureDetector(
          onTap: _isEditing 
              ? () async {
                  await Navigator.push(context, PageRouteBuilder(
                    pageBuilder: (context, animation, _) => FaceIdPage(
                      userName: _data.name,
                      childId: widget.isChild ? _data.childId : null, 
                    ),
                    transitionsBuilder: (context, animation, _, child) =>
                        SlideTransition(
                          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                              .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                          child: child),
                    transitionDuration: const Duration(milliseconds: 380)));
                  
                  if (mounted) _fetchProfile();
                }
              : null,
          child: Stack(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isEditing ? _C.accent.withOpacity(.80) : Colors.white.withOpacity(.25),
                  width: _isEditing ? 2.5 : 2.0)),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: (imageUrl != null && imageUrl.isNotEmpty)
                  ? CachedNetworkImage(
                    key: ValueKey(imageUrl),
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      width: 80, height: 80,
                      placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      errorWidget: (context, url, error) => Text(
                        _data.name.isNotEmpty ? _data.name[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32)),
                    )
                  : Text(
                      _data.name.isNotEmpty ? _data.name[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 32)),
            ),
            // التعديل 4: إظهار أيقونة الكاميرا للجميع في وضع التعديل
            if (_isEditing) 
              Positioned(bottom: 0, right: 0,
                child: Container(width: 26, height: 26,
                  decoration: BoxDecoration(color: _C.accent, shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                    boxShadow: [BoxShadow(color: _C.accent.withOpacity(.40),
                      blurRadius: 8, offset: const Offset(0, 3))]),
                  child: const Icon(Icons.camera_alt_rounded, size: 13, color: Colors.white))),
          ]),
        ),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_data.name.isEmpty ? 'Your Profile' : _data.name,
              style: const TextStyle(color: Colors.white, fontSize: 20,
                  fontWeight: FontWeight.w800, height: 1.1)),
          const SizedBox(height: 4),
          Text(_data.email, style: TextStyle(color: Colors.white.withOpacity(.65), fontSize: 12)),
          const SizedBox(height: 8),
          if (age != 'N/A')
            Row(children: [
              _infoPill(Icons.cake_outlined, '$age yrs'),
              const SizedBox(width: 6),
              if (_data.gender.isNotEmpty) _infoPill(Icons.person_outline_rounded, _data.gender),
            ]),
          if (hasAllergy) ...[
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.warning_amber_rounded, size: 12, color: Colors.red[200]),
              const SizedBox(width: 4),
              Text('Allergic to ${_data.allergies}',
                  style: TextStyle(color: Colors.red[200], fontSize: 11, fontWeight: FontWeight.w700)),
            ]),
          ],
        ])),
        if (_data.bloodType.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _C.red.withOpacity(.85),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: _C.red.withOpacity(.30),
                blurRadius: 10, offset: const Offset(0, 4))]),
            child: Column(children: [
              Icon(Icons.bloodtype_outlined, size: 14, color: Colors.white.withOpacity(.80)),
              const SizedBox(height: 3),
              Text(_data.bloodType, style: const TextStyle(color: Colors.white,
                  fontSize: 16, fontWeight: FontWeight.w900)),
            ]),
          ),
      ]),
    );
  }

  Widget _infoPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: Colors.white.withOpacity(.12),
          borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: Colors.white.withOpacity(.75)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(.85),
            fontSize: 11, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  // ── Card wrapper ───────────────────────────────────────────────────────────
  Widget _buildCard({required IconData icon, required Color iconColor,
      required String title, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(color: const Color(0xFF3A6EA5).withOpacity(.07),
            blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: _C.fieldBg.withOpacity(.55),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Row(children: [
            Container(width: 30, height: 30,
              decoration: BoxDecoration(color: iconColor.withOpacity(.12),
                  borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, size: 15, color: iconColor)),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(color: _C.navy, fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
        ),
        Divider(color: _C.divider, height: 1),
        Padding(padding: const EdgeInsets.all(16), child: child),
      ]),
    );
  }

  // ── Text field ─────────────────────────────────────────────────────────────
  Widget _field(String label, TextEditingController ctrl, {
    IconData? icon, bool enabled = true, bool locked = false,
    String? hint, TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
            color: _C.steel, letterSpacing: 1.2)),
        if (locked) ...[
          const SizedBox(width: 6),
          Icon(Icons.lock_rounded, size: 10, color: _C.steel),
        ],
      ]),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: enabled ? Colors.white : _C.fieldBg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: enabled ? _C.focusBorder : _C.fieldBorder,
            width: enabled ? 1.5 : 1.0)),
        child: TextField(
          controller: ctrl, enabled: enabled,
          keyboardType: keyboardType, inputFormatters: inputFormatters,
          style: TextStyle(fontSize: 14, color: enabled ? _C.navy : _C.steel,
              fontWeight: FontWeight.w500),
          
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: _C.steel.withOpacity(.45), fontSize: 13),
            prefixIcon: icon != null ? Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Icon(icon, size: 16, color: enabled ? _C.focusBorder : _C.steel)) : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: locked ? Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.lock_rounded, size: 14, color: _C.steel.withOpacity(.5))) : null,
            suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: InputBorder.none, disabledBorder: InputBorder.none,
          ),
        ),
      ),
    ]);
  }

  Widget _datePicker() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('DATE OF BIRTH', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      GestureDetector(
        onTap: _isEditing ? _pickDate : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            color: _isEditing ? Colors.white : _C.fieldBg,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: _isEditing ? _C.focusBorder : _C.fieldBorder,
              width: _isEditing ? 1.5 : 1.0)),
          child: Row(children: [
            Icon(Icons.calendar_today_outlined, size: 15,
                color: _isEditing ? _C.focusBorder : _C.steel),
            const SizedBox(width: 8),
            Expanded(child: Text(
              _birthdateCtrl.text.isEmpty ? 'Select date' : _birthdateCtrl.text,
              style: TextStyle(fontSize: 13,
                color: _birthdateCtrl.text.isEmpty ? _C.steel.withOpacity(.45)
                    : (_isEditing ? _C.navy : _C.steel),
                fontWeight: FontWeight.w500))),
          ]),
        ),
      ),
    ]);
  }

  Widget _dropdown({required String label, required String? value,
      required List<String> items, required String hint, required bool enabled,
      required ValueChanged<String?> onChanged}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value, onChanged: enabled ? onChanged : null,
        hint: Text(hint, style: TextStyle(color: _C.steel.withOpacity(.45), fontSize: 13)),
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          filled: true, fillColor: enabled ? Colors.white : _C.fieldBg,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: enabled ? _C.focusBorder : _C.fieldBorder,
                  width: enabled ? 1.5 : 1.0)),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: _C.fieldBorder)),
        ),
        items: items.map((e) => DropdownMenuItem(value: e,
            child: Text(e, style: TextStyle(fontSize: 14, color: _C.navy)))).toList(),
      ),
    ]);
  }

  Widget _textArea(String label, TextEditingController ctrl, {
    IconData? icon, bool enabled = true, int maxLines = 2,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: enabled ? Colors.white : _C.fieldBg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: enabled ? _C.focusBorder : _C.fieldBorder,
              width: enabled ? 1.5 : 1.0)),
        child: TextField(
          controller: ctrl, enabled: enabled, maxLines: maxLines,
          style: TextStyle(fontSize: 14, color: enabled ? _C.navy : _C.steel,
              fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            prefixIcon: icon != null ? Padding(
              padding: const EdgeInsets.only(left: 12, right: 8, top: 4),
              child: Icon(icon, size: 16, color: enabled ? _C.focusBorder : _C.steel)) : null,
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            border: InputBorder.none, disabledBorder: InputBorder.none,
          ),
        ),
      ),
    ]);
  }

  Widget _bigBtn({required String label, required IconData icon,
      required Color color, VoidCallback? onTap,
      bool outlined = false, bool loading = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(16),
          border: outlined ? Border.all(color: color, width: 1.5) : null,
          boxShadow: outlined ? [] : [BoxShadow(
            color: color.withOpacity(.30), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (loading)
            SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation(outlined ? color : Colors.white)))
          else
            Icon(icon, size: 18, color: outlined ? color : Colors.white),
          const SizedBox(width: 9),
          Text(label, style: TextStyle(
            color: outlined ? color : Colors.white,
            fontSize: 15, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}