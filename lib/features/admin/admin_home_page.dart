import 'package:flutter/material.dart';
import '../../core/api_service.dart';
import '../auth/login_page.dart';
import 'dart:math' as math;
import 'create_paramedic_page.dart';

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
  static const divider     = Color(0xFFE8F0FA);
  static const green       = Color(0xFF27AE60);
  static const greenBg     = Color(0xFFF0FFF4);
  static const amber       = Color(0xFFB7791F);
  static const amberBg     = Color(0xFFFFF8E6);
  static const red         = Color(0xFFE53E3E);
  static const redBg       = Color(0xFFFFF5F5);
  static const teal        = Color(0xFF2C7A7B);
  static const tealBg      = Color(0xFFE6FFFA);
  static const mutedGrey   = Color(0xFF4A5568);
  static const greyBg      = Color(0xFFF7FAFC);
}

// ─────────────────────────────────────────────
// Models
// ─────────────────────────────────────────────
enum StaffStatus { active, pending, disabled }

class StaffMember {
  final String id;
  String fullname;
  String email;
  String role;
  String badgeid;
  String phone;
  String station;
  String shift;
  StaffStatus status;
  StaffMember({
    required this.id, required this.fullname, required this.email,
    required this.role, required this.badgeid, required this.phone,
    required this.station, required this.shift, required this.status,
  });
}

class ScanLog {
  final String id, timestamp, doctorName, patientName, accuracy;
  const ScanLog({required this.id, required this.timestamp,
      required this.doctorName, required this.patientName,
      required this.accuracy});
}

// ─────────────────────────────────────────────
// Background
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
    blob(Offset(w*.88 + math.sin(t*math.pi*2)*16, h*.08), w*.5, const Color(0xFFFFD4B8), .55);
    blob(Offset(w*.08 + math.cos(t*math.pi*2+1.3)*12, h*.82), w*.55, const Color(0xFFB8D8FF), .50);
    blob(Offset(w*.5, h*.4 + math.sin(t*math.pi*2+2)*10), w*.28, const Color(0xFFD4CCFF), .32);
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
    builder: (_, __) => CustomPaint(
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
// Admin Home Page
// ─────────────────────────────────────────────
class AdminHomePage extends StatefulWidget {
  final String adminName;
  final String adminRole;
  const AdminHomePage({
    super.key,
    this.adminName = 'System Admin',
    this.adminRole = 'Admin',
  });
  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _keys = {};
  late final AnimationController _enterCtrl;
  final _searchCtrl = TextEditingController();
  String _query = '';
  int _tab = 0; // 0 = Staff, 1 = Scan Logs

   List<StaffMember> _staff = [];
  Future<void> fetchStaff() async {

  try {
    final data = await ApiService.instance.get('/paramedic/all');
    print(data); // 🔥 أضيفي هذا السطر

    final raw = data['paramedics'] ?? [];
    final list = raw is List ? raw : [];

    print("API DATA: $data");
    print("LIST: $list");
    setState(() {
      _staff = list.map((e) => StaffMember(
        id: (e['paramedicid'] ?? '').toString(),
        fullname: e['fullname'] ?? e['fullname'] ?? '',
        email: e['email']  ?? '',
        role: e['role'] ?? 'paramedic',
        badgeid: e['badgeid'] ?? e['badgeid'] ?? '',
        phone: e['phone'] ?? e['phone'] ?? '',
        station: e['station']  ?? '',
        shift: e['shift']  ?? '',
        status: switch ((e['status'] ?? 'active').toString().toLowerCase()) {
          'pending' => StaffStatus.pending,
          'disabled' => StaffStatus.disabled,
          _ => StaffStatus.active,
        }, 
      )).toList();
    });

  } catch (e) {
    print("ERROR: $e");
  }
}
   List<ScanLog> _logs = [];
   Future<void> fetchLogs() async {
    setState(() => _loadingLogs = true);
    try {
      final data = await ApiService.instance.get('/paramedic/scan-logs');
      final raw = data['logs'] ?? [];
      setState(() {
        _logs = (raw as List).map((e) => ScanLog(
          id: e['logid'].toString(),
          timestamp: e['scantime'].toString().substring(0, 16),
          doctorName: e['paramedic_name'] ?? '',
          patientName: e['patient_name'] ?? '',
          accuracy: '${e['accuracy']}%',
        )).toList();
      });
    } catch (e) {
      print("LOGS ERROR: $e");
    }
    finally {
      setState(() => _loadingLogs = false);
    }
  }
  bool _loadingLogs = false;
  bool _logsLoaded = false;
  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800))..forward();
    _searchCtrl.addListener(
        () => setState(() => _query = _searchCtrl.text.trim().toLowerCase()));
  

  _searchCtrl.addListener(
    () => setState(() => _query = _searchCtrl.text.trim().toLowerCase()),
  );

  fetchStaff();
  //fetchLogs();
  }
  void _onTabSelected(int idx) {
  setState(() => _tab = idx);

  if (idx == 1 && !_logsLoaded && !_loadingLogs) {
    fetchLogs();
  }
}
  @override
  void dispose() {
    _enterCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<StaffMember> get _filtered {
    if (_query.isEmpty) return _staff;
    return _staff.where((s) =>
        s.fullname.toLowerCase().contains(_query) ||
        s.email.toLowerCase().contains(_query) ||
        s.badgeid.toLowerCase().contains(_query)).toList();
  }

  // ─── Build ────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: _AnimatedBg()),
        SafeArea(
          child: Column(children: [
            _buildNav(),
            _buildHeroStrip(),
            _buildStatsRow(),
            _buildTabBar(),
            Expanded(child: _tab == 0
                ? _buildStaffList()
                : _buildLogsList()),
          ]),
        ),
      ]),
      floatingActionButton: _tab == 0
    ? FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, _, child) => const CreateParamedicPage(),
              transitionsBuilder: (context, anim, _, child) => SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1, 0), end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: anim, curve: Curves.easeOutCubic)),
                child: child,
              ),
              transitionDuration: const Duration(milliseconds: 380),
            ),
          );

          fetchStaff(); // 🔥
        },
        backgroundColor: _C.accent,
        icon: const Icon(Icons.person_add_outlined, color: Colors.white),
        label: const Text(
          'New Staff',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      )
    : null,
    );
    
  }
  
 void scrollToPending() async {
    final index = _filtered.indexWhere(
      (s) => s.status == StaffStatus.pending,
    );

    if (index == -1) return;

    // 🔥 أول إشي نقرّب للمكان
    await _scrollController.animateTo(
      index * 140.0,
      duration: Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );

    // 🔥 بعدين نضبطه بالزبط باستخدام key
    final id = _filtered[index].id;
    final key = _keys[id];

    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  // ─── Top nav ──────────────────────────────────
  Widget _buildNav() {
    return Container(
      height: 60,
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .95),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .08),
          blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: _C.accent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(
              color: _C.accent.withOpacity( .32),
              blurRadius: 10, offset: const Offset(0, 3))],
          ),
          alignment: Alignment.center,
          child: const Text('S', style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ),
        const SizedBox(width: 9),
        Expanded(child: Text('ADMIN', style: TextStyle(
            color: _C.navy, fontWeight: FontWeight.w800,
            fontSize: 13, letterSpacing: 2.5))),
        // Avatar + name
        Column(mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
          Text(widget.adminName, style: TextStyle(
              color: _C.navy, fontWeight: FontWeight.w700, fontSize: 12),
              overflow: TextOverflow.ellipsis),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: _C.fieldBg, borderRadius: BorderRadius.circular(99)),
            child: Text(widget.adminRole.toUpperCase(),
                style: TextStyle(color: _C.navyMid,
                    fontSize: 8, fontWeight: FontWeight.w800,
                    letterSpacing: .8)),
          ),
        ]),
        const SizedBox(width: 10),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _C.fieldBg,
            border: Border.all(color: _C.accent, width: 1.8)),
          alignment: Alignment.center,
          child: Text(
            widget.adminName.isNotEmpty
                ? widget.adminName[0].toUpperCase() : 'A',
            style: TextStyle(color: _C.navy,
                fontWeight: FontWeight.w800, fontSize: 14)),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () => Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (context, _, child) => const LoginPage(),
              transitionsBuilder: (context, anim, _, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 350),
            ),
            (route) => false,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _C.redBg, borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: _C.red.withOpacity( .3))),
            child: Text('Logout', style: TextStyle(
                color: _C.red, fontSize: 12,
                fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }

  // ─── Hero strip ───────────────────────────────
  Widget _buildHeroStrip() {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.1, .5, curve: Curves.easeOut)),
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [_C.navy, _C.navyMid]),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(
            color: _C.navy.withOpacity( .25),
            blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('Medical Staff Hub', style: const TextStyle(
                color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Manage credentials & scan logs',
                style: TextStyle(
                    color: Colors.white.withOpacity( .65),
                    fontSize: 13)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity( .15),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                  color: Colors.white.withOpacity( .2))),
            child: Row(children: [
              Icon(Icons.shield_outlined,
                  size: 15, color: Colors.white.withOpacity( .8)),
              const SizedBox(width: 6),
              Text('Secure', style: TextStyle(
                  color: Colors.white.withOpacity( .9),
                  fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ]),
      ),
    );
  }

  // ─── Stats row ────────────────────────────────
  Widget _buildStatsRow() {
    final total   = _staff.length;
    final active  = _staff.where((s) => s.status == StaffStatus.active).length;
    final pending = _staff.where((s) => s.status == StaffStatus.pending).length;
    final logs    = _logs.length;

    return FadeTransition(
      opacity: CurvedAnimation(parent: _enterCtrl,
          curve: const Interval(.2, .6, curve: Curves.easeOut)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
        child: Row(children: [
          Expanded(child: _stat('$total', 'Staff',
              Icons.people_outline_rounded, _C.navyMid, _C.fieldBg)),
          const SizedBox(width: 8),
          Expanded(child: _stat('$active', 'Active',
              Icons.check_circle_outline_rounded, _C.green, _C.greenBg)),
          const SizedBox(width: 8),
          
           Expanded(
            child: GestureDetector(
              onTap: () {
                final pendingUser = _staff.firstWhere(
                  (s) => s.status == StaffStatus.pending,
                  orElse: () => _staff.first,
                );

                scrollToPending();
              },
              child: _stat('$pending', 'Pending',
                  Icons.hourglass_empty_rounded, _C.amber, _C.amberBg),
            ),
          ),
          Expanded(child: _stat('$logs', 'Logs',
              Icons.document_scanner_outlined, _C.teal, _C.tealBg)),
         
        ]),
      ),
    );
  }

  Widget _stat(String val, String label,
      IconData icon, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .90),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .05),
          blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(children: [
        Container(
          width: 30, height: 30,
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 15, color: color),
        ),
        const SizedBox(height: 7),
        Text(val, style: TextStyle(
            color: _C.navy, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(
            color: _C.steel, fontSize: 10, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  // ─── Tab bar ──────────────────────────────────
  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: _C.fieldBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _C.fieldBorder),
        ),
        child: Row(children: [
          Expanded(child: _tabChip('Staff', Icons.badge_outlined, 0)),
          Expanded(child: _tabChip('Scan Logs',
              Icons.document_scanner_outlined, 1)),
        ]),
      ),
    );
  }

  Widget _tabChip(String label, IconData icon, int idx) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () {
        setState(() => _tab = idx);

        if (idx == 1) {
          fetchLogs(); // 🔥 ينطلب بس لما تفتحي Scan Logs
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: active ? [BoxShadow(
            color: const Color(0xFF3A6EA5).withOpacity( .10),
            blurRadius: 8, offset: const Offset(0, 2))] : [],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 14,
              color: active ? _C.accent : _C.steel),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(
              color: active ? _C.navy : _C.steel,
              fontSize: 13,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500)),
        ]),
      ),
    );
  }

  // ─── Staff list ───────────────────────────────
  Widget _buildStaffList() {
    return Column(children: [
      // Search bar
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity( .92),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _C.fieldBorder),
          ),
          child: Row(children: [
            const SizedBox(width: 12),
            Icon(Icons.search_rounded, size: 17, color: _C.steel),
            const SizedBox(width: 8),
            Expanded(child: TextField(
              controller: _searchCtrl,
              style: TextStyle(fontSize: 13, color: _C.navy),
              decoration: InputDecoration(
                hintText: 'Search by name, email or ID...',
                hintStyle: TextStyle(
                    color: _C.steel.withOpacity( .5), fontSize: 13),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            )),
            if (_query.isNotEmpty)
              GestureDetector(
                onTap: () => _searchCtrl.clear(),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Icon(Icons.close_rounded,
                      size: 16, color: _C.steel),
                ),
              ),
          ]),
        ),
      ),
      Expanded(
        child: _filtered.isEmpty
            ? Center(child: Text('No staff found.',
                style: TextStyle(color: _C.steel)))
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 100),
                itemCount: _filtered.length,
                itemBuilder: (_, i) => _staffCard(_filtered[i]),
                controller: _scrollController,
              ),
      ),
    ]);
  }
  
  Widget _staffCard(StaffMember s) {
    final statusColor = switch (s.status) {
      StaffStatus.active   => _C.green,
      StaffStatus.pending  => _C.amber,
      StaffStatus.disabled => _C.mutedGrey,
    };
    final statusBg = switch (s.status) {
      StaffStatus.active   => _C.greenBg,
      StaffStatus.pending  => _C.amberBg,
      StaffStatus.disabled => _C.greyBg,
    };
    final statusLabel = switch (s.status) {
      StaffStatus.active   => 'Active',
      StaffStatus.pending  => 'Pending',
      StaffStatus.disabled => 'Disabled',
    };
    _keys.putIfAbsent(s.id, () => GlobalKey());


    return Container(
       key: _keys[s.id],
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .93),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .06),
          blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Top row: avatar + name + status
          Row(children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: _C.fieldBg,
                shape: BoxShape.circle,
                border: Border.all(color: _C.fieldBorder, width: 1.2)),
              alignment: Alignment.center,
              child: Text(s.fullname[0].toUpperCase(),
                  style: TextStyle(color: _C.navy,
                      fontWeight: FontWeight.w800, fontSize: 17)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(s.fullname, style: TextStyle(
                  color: _C.navy, fontSize: 14,
                  fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(s.email, style: TextStyle(
                  color: _C.steel, fontSize: 12)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(8)),
              child: Text(statusLabel.toUpperCase(),
                  style: TextStyle(color: statusColor,
                      fontSize: 9, fontWeight: FontWeight.w800,
                      letterSpacing: .5)),
            
            ),
          ]),

          const SizedBox(height: 12),
          Divider(color: _C.divider, height: 1),
          const SizedBox(height: 12),

          // Info chips
          Wrap(spacing: 8, runSpacing: 6, children: [
            _chip(Icons.badge_outlined, s.role),
            _chip(Icons.fingerprint_rounded, s.badgeid),
            _chip(Icons.location_on_outlined, s.station),
            _chip(Icons.schedule_outlined, s.shift),
          ]),

          const SizedBox(height: 14),

          // Action buttons
          Row(children: [
            Expanded(child: _btn('Edit',
                Icons.edit_outlined, _C.fieldBg, _C.navyMid,
                () => _showEditDialog(s))),
            const SizedBox(width: 8),
            if (s.status == StaffStatus.pending)
              Expanded(child: _btn('Approve',
                  Icons.check_rounded, _C.greenBg, _C.green,
                  () => _approve(s)))
            else ...[
              Expanded(child: _btn(
                s.status == StaffStatus.disabled ? 'Enable' : 'Disable',
                s.status == StaffStatus.disabled
                    ? Icons.toggle_on_outlined
                    : Icons.toggle_off_outlined,
                _C.fieldBg, _C.navyMid, () => _toggleStatus(s))),
              const SizedBox(width: 8),
              _iconBtn(Icons.delete_outline_rounded,
                  _C.redBg, _C.red, () => _confirmDelete(s)),
            ],
          ]),
        ]),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _C.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _C.fieldBorder)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: _C.steel),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(
            color: _C.navyMid, fontSize: 11.5,
            fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _btn(String label, IconData icon,
      Color bg, Color fg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withOpacity( .2))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(
              color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color bg,
      Color fg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withOpacity( .2))),
        child: Icon(icon, size: 17, color: fg),
      ),
    );
  }

  // ─── Scan logs list ───────────────────────────
  Widget _buildLogsList() {
    if (_loadingLogs && _logs.isEmpty) {
        return Center(child: CircularProgressIndicator());
      }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 36),
      itemCount: _logs.length,
      itemBuilder: (_, i) => _logCard(_logs[i]),
      controller: _scrollController,
    );
  }

  Widget _logCard(ScanLog log) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity( .93),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.fieldBorder),
        boxShadow: [BoxShadow(
          color: const Color(0xFF3A6EA5).withOpacity( .06),
          blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        // Timestamp + accuracy
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: _C.accentLight,
              borderRadius: BorderRadius.circular(8)),
            child: Text(log.timestamp,
                style: TextStyle(color: _C.accent,
                    fontSize: 11, fontWeight: FontWeight.w700)),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _C.tealBg,
              borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.verified_outlined, size: 12, color: _C.teal),
              const SizedBox(width: 4),
              Text(log.accuracy, style: TextStyle(
                  color: _C.teal, fontSize: 11,
                  fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),

        const SizedBox(height: 12),
        Divider(color: _C.divider, height: 1),
        const SizedBox(height: 12),

        Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('RESPONDER', style: TextStyle(
                color: _C.steel, fontSize: 9.5,
                fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 3),
            Text(log.doctorName, style: TextStyle(
                color: _C.navyMid, fontSize: 13,
                fontWeight: FontWeight.w600)),
          ])),
          Container(width: 1, height: 36,
              color: _C.divider),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('PATIENT', style: TextStyle(
                color: _C.steel, fontSize: 9.5,
                fontWeight: FontWeight.w700, letterSpacing: 1)),
            const SizedBox(height: 3),
            Text(log.patientName, style: TextStyle(
                color: _C.navy, fontSize: 13,
                fontWeight: FontWeight.w700)),
          ])),
        ]),
      ]),
    );
  }

  // ─── Edit dialog ──────────────────────────────
  void _showEditDialog(StaffMember s) {
    final nameCtrl    = TextEditingController(text: s.fullname);
    final idCtrl      = TextEditingController(text: s.badgeid);
    final phoneCtrl  = TextEditingController(text: s.phone);
    final stationCtrl = TextEditingController(text: s.station);
    String shift  = s.shift;
    String status = s.status.name;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Container(
          height: MediaQuery.of(context).size.height * .88,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F9FF),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28)),
          ),
          child: Column(children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: _C.fieldBorder,
                borderRadius: BorderRadius.circular(2)),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: _C.accentLight,
                    borderRadius: BorderRadius.circular(11)),
                  child: Icon(Icons.edit_outlined,
                      size: 18, color: _C.accent),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text('Edit Staff Credentials',
                    style: TextStyle(color: _C.navy,
                        fontSize: 17, fontWeight: FontWeight.w800))),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Icon(Icons.close_rounded,
                      size: 20, color: _C.steel)),
              ]),
            ),
            Divider(color: _C.divider,
                height: 20, indent: 20, endIndent: 20),
            // Fields
            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(children: [
                _sheetField('Full Name', nameCtrl,
                    Icons.badge_outlined),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _sheetField('Badge ID', idCtrl,
                      Icons.fingerprint_rounded)),
                  const SizedBox(width: 12),
                  Expanded(child: _sheetFieldDisabled(
                      'Email', s.email)),
                ]),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _sheetField('Phone', phoneCtrl,
                      Icons.phone_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _sheetField('Station', stationCtrl,
                      Icons.location_on_outlined)),
                ]),
                const SizedBox(height: 14),
                _sheetDropdown('Work Shift', shift,
                    ['Day Shift', 'Night Shift', 'On Call'],
                    (v) => setSheet(() => shift = v!)),
                const SizedBox(height: 14),
                _sheetDropdown('Account Status', status,
                    ['active', 'pending', 'disabled'],
                    (v) => setSheet(() => status = v!)),
                const SizedBox(height: 28),
                // Save
                GestureDetector(
                  onTap: () async {
                    try {
                      await ApiService.instance.put(
                        '/paramedic/update/${s.id}', // 🔥 لازم نسوي endpoint
                        {
                          "fullname": nameCtrl.text,
                          "badgeid": idCtrl.text,
                          "phone": phoneCtrl.text,
                          "station": stationCtrl.text,
                          "shift": shift,
                          "status": status,
                        },
                      );

                      Navigator.pop(ctx);

                      // تحديث الواجهة
                      setState(() {
                        s.fullname = nameCtrl.text;
                        s.badgeid = idCtrl.text;
                        s.phone = phoneCtrl.text;
                        s.station = stationCtrl.text;
                        s.shift = shift;
                        s.status = StaffStatus.values.firstWhere(
                          (e) => e.name == status,
                          orElse: () => StaffStatus.active,
                        );
                      });

                      _showSnack('Updated successfully', _C.green);

                    } catch (e) {
                      _showSnack('Update failed', _C.red);
                    }
                  },
                  child: Container(
                    width: double.infinity, height: 54,
                    decoration: BoxDecoration(
                      color: _C.accent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(
                        color: _C.accent.withOpacity( .40),
                        blurRadius: 18, offset: const Offset(0, 7))],
                    ),
                    alignment: Alignment.center,
                    child: const Text('Save Changes',
                        style: TextStyle(color: Colors.white,
                            fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
                ),
              ]),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _sheetField(String label, TextEditingController ctrl,
      IconData icon) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      TextField(
        controller: ctrl,
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(icon, size: 17, color: _C.steel),
          ),
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 14),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.accent, width: 1.5)),
        ),
      ),
    ]);
  }

  Widget _sheetFieldDisabled(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: _C.greyBg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _C.fieldBorder)),
        child: Row(children: [
          Icon(Icons.lock_outline_rounded, size: 15, color: _C.steel),
          const SizedBox(width: 8),
          Expanded(child: Text(value,
              style: TextStyle(color: _C.steel, fontSize: 13),
              overflow: TextOverflow.ellipsis)),
        ]),
      ),
    ]);
  }

  Widget _sheetDropdown(String label, String value,
      List<String> items, ValueChanged<String?> onChange) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w700,
          color: _C.steel, letterSpacing: 1.2)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: items.contains(value) ? value : null,
        onChanged: onChange,
        style: TextStyle(fontSize: 14, color: _C.navy),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 14),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.fieldBorder)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: _C.accent, width: 1.5)),
        ),
        items: items.map((e) => DropdownMenuItem(
          value: e,
          child: Text(e, style: TextStyle(fontSize: 14)),
        )).toList(),
      ),
    ]);
  }

  // ─── Actions ──────────────────────────────────
  Future<void> _approve(StaffMember s) async {
    try {
      await ApiService.instance.put(
        '/paramedic/status/${s.id}',
        {'status': 'active'},
      );

      setState(() {
        s.status = StaffStatus.active;
      });

      _showSnack('${s.fullname} approved.', _C.green);
    } catch (e) {
      _showSnack('Failed to approve.', _C.red);
    }
  }

  Future<void> _toggleStatus(StaffMember s) async {
    final newStatus =
        s.status == StaffStatus.disabled ? 'active' : 'disabled';

    try {
      await ApiService.instance.put(
        '/paramedic/status/${s.id}',
        {'status': newStatus},
      );

      setState(() {
        s.status = newStatus == 'disabled'
            ? StaffStatus.disabled
            : StaffStatus.active;
      });

      _showSnack('Status updated.', _C.navyMid);
    } catch (e) {
      _showSnack('Failed to update status.', _C.red);
    }
  }

  void _confirmDelete(StaffMember s) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: _C.fieldBorder,
              borderRadius: BorderRadius.circular(2)),
          ),
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: _C.redBg, shape: BoxShape.circle),
            child: Icon(Icons.delete_outline_rounded,
                size: 26, color: _C.red),
          ),
          const SizedBox(height: 14),
          Text('Delete Staff Account?', style: TextStyle(
              color: _C.navy, fontSize: 17,
              fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('Are you sure you want to remove ${s.fullname}?\nThis action cannot be undone.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _C.steel, fontSize: 13,
                  height: 1.5)),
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
                child: Text('Cancel', style: TextStyle(
                    color: _C.navyMid, fontWeight: FontWeight.w600)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(
              onTap: () async  {
                Navigator.pop(ctx);
                 try {
                await ApiService.instance.delete(
                  '/paramedic/delete/${s.id}',
                );
                setState(() =>
                    _staff.removeWhere((m) => m.id == s.id));
                _showSnack('${s.fullname} removed.', _C.red);
              } catch (e) {
                _showSnack('Failed to delete. Try again.', _C.red);
              }},

              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: _C.red,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(
                    color: _C.red.withOpacity( .30),
                    blurRadius: 12, offset: const Offset(0, 4))]),
                alignment: Alignment.center,
                child: const Text('Yes, Delete',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.w700)),
              ),
            )),
          ]),
          const SizedBox(height: 8),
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
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }
}