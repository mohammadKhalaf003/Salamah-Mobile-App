import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Model بسيط لبيانات المستخدم المحفوظة في الجلسة
// ─────────────────────────────────────────────────────────────────────────────
class UserSession {
  final int userId;
  final String role;
  final String email;
  final String name;
  final String mobile;
  final String nationalityId;
  final String birthdate;
  final String? imageUrl;
  final int childrenCount;

  const UserSession({
    required this.userId,
    required this.role,
    required this.email,
    required this.name,
    required this.mobile,
    required this.nationalityId,
    required this.birthdate,
    this.imageUrl,
    this.childrenCount = 0,
  });

  UserSession copyWith({
    String? name,
    String? imageUrl,
    int? childrenCount,
    String? mobile,
    String? nationalityId,
    String? birthdate,
  }) =>
      UserSession(
        userId: userId,
        role: role,
        email: email,
        name: name ?? this.name,
        mobile: mobile ?? this.mobile,
        nationalityId: nationalityId ?? this.nationalityId,
        birthdate: birthdate ?? this.birthdate,
        imageUrl: imageUrl ?? this.imageUrl,
        childrenCount: childrenCount ?? this.childrenCount,
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// AuthProvider — إدارة الجلسة والتسجيل والدخول
// ─────────────────────────────────────────────────────────────────────────────
class AuthProvider extends ChangeNotifier {
  final _secureStorage = const FlutterSecureStorage();
  bool _isBiometricLocked = false;
  int _bioAttempts = 0;
  int _pinAttempts = 0;
  bool _isPinLocked = false;
  UserSession? _session;
  bool _isLoading = false;
  

  UserSession? get session => _session;
  bool get isBiometricLocked => _isBiometricLocked;
  bool get isPinLocked => _isPinLocked;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _session != null;

  // ──  استعادة الجلسة من SharedPreferences عند فتح التطبيق ───────────
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) return false;

    try {
      // التحقق من صلاحية التوكن عبر الـ profile
      final data = await ApiService.instance.get('/user/profile');
      _session = _buildSession(
        prefs: prefs,
        profile: data,
      );
      notifyListeners();
      return true;
    } catch (_) {
      await _clearPrefs();
      return false;
    }
  }

  Future<void> enableBiometrics(String email, String password) async {
    await _secureStorage.write(key: 'saved_email', value: email);
    await _secureStorage.write(key: 'saved_password', value: password);
    await _secureStorage.delete(key: 'saved_pin');
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_method', 'biometric'); 
    notifyListeners();
  }

  Future<void> enablePIN(String email, String password, String pin) async {
    await _secureStorage.write(key: 'saved_email', value: email);
    await _secureStorage.write(key: 'saved_password', value: password);
    await _secureStorage.write(key: 'saved_pin', value: pin); 

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_method', 'pin'); 
    notifyListeners();
  }

  // استرجاع البيانات وعمل Login تلقائي
  Future<String?> loginWithBiometrics() async {
    final email = await _secureStorage.read(key: 'saved_email');
    final pass = await _secureStorage.read(key: 'saved_password');
    
    if (email != null && pass != null) {
      return await login(email: email, password: pass);
    }
    return "No saved credentials found";
  }

  Future<String?> loginWithPIN(String enteredPin) async {
    final savedPin = await _secureStorage.read(key: 'saved_pin');
    if (savedPin == enteredPin) {
      final email = await _secureStorage.read(key: 'saved_email');
      final pass = await _secureStorage.read(key: 'saved_password');
      return await login(email: email!, password: pass!);
    }
    return "الرمز السري غير صحيح";
  }


  bool _statusLoaded = false;
  // تحميل حالة القفل عند تشغيل التطبيق
  Future<void> loadBiometricStatus() async {
    if (_statusLoaded) return; // ← إذا محمّل قبل ما تعيد التحميل
    _statusLoaded = true;
    final prefs = await SharedPreferences.getInstance();
  _isBiometricLocked = prefs.getBool('bio_locked') ?? false;
  _bioAttempts       = prefs.getInt('bio_attempts') ?? 0;
  _isPinLocked       = prefs.getBool('pin_locked') ?? false;
  _pinAttempts       = prefs.getInt('pin_attempts') ?? 0;
  notifyListeners();
}


  Future<void> handleFailedAttempt({bool isPin = false}) async {
      _bioAttempts++;

  final prefs = await SharedPreferences.getInstance();
  
  if (isPin) {
    _pinAttempts++;
    await prefs.setInt('pin_attempts', _pinAttempts);
    if (_pinAttempts >= 3) {
      _isPinLocked = true;
      await prefs.setBool('pin_locked', true);
    }
  } else {
    _bioAttempts++;
    await prefs.setInt('bio_attempts', _bioAttempts);
    if (_bioAttempts >= 2) {
      _isBiometricLocked = true;
      await prefs.setBool('bio_locked', true);
    }
  }
  notifyListeners();
}

  Future<void> lockBiometrics() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bio_locked', true);
    _isBiometricLocked = true;
    notifyListeners();
  }



  // ── Login ──────────────────────────────────────────────────────────────────
  Future<String?> login({
    required String email,
    required String password,
    String? nationalId, 
    bool resetBioLock = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final body = <String, dynamic>{
        'email': email.trim().toLowerCase(),
        'password': password,
        if (nationalId != null && nationalId.isNotEmpty)
          'national_id': nationalId,
      };

      final res = await ApiService.instance.post('/auth/login', body);
      final prefs = await SharedPreferences.getInstance();

      if (resetBioLock) {
  _statusLoaded      = true;
  _isBiometricLocked = false;
  _bioAttempts       = 0;
  _isPinLocked       = false;
  _pinAttempts       = 0;
  await prefs.setBool('bio_locked', false);
  await prefs.setInt('bio_attempts', 0);
  await prefs.setBool('pin_locked', false);
  await prefs.setInt('pin_attempts', 0);
}
      final String role = res['role'];

      
      await prefs.setString('access_token', res['access_token']);
      await prefs.setString('role', res['role']);
      await prefs.setInt('user_id', res['user_id']);

      String profilePath;
      if (role == 'admin') {
        profilePath = '/admin/profile'; 
      } else if (role == 'paramedic') {
        profilePath = '/paramedic/profile'; 
      } else {
        profilePath = '/user/profile'; 
      }

      final profile = await ApiService.instance.get(profilePath);

      
      int childrenCount = 0;
      if (res['role'] == 'citizen') {
        try {
          final children = await ApiService.instance.get('/user/children');
          childrenCount = children['count'] ?? 0;
        } catch (_) {}
      }

   
      

      _session = _buildSession(
        prefs: prefs,
        profile: profile,
        childrenCount: childrenCount,
      );

      notifyListeners();

      return null; // نجاح
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
      return "الإيميل أو كلمة المرور غير صحيحة"; //
    }
    return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> initiateForgotPassword(String email) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.post('/auth/forgot-password', {
        'email': email.trim().toLowerCase(),
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> resetPassword(String email, String otp, String newPassword) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.post('/auth/reset-password', {
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
        'new_password': newPassword,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> verifyResetCode(String email, String otp) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.post('/auth/verify-reset-code', {
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
      });
      return null; // الكود صح
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Registration: Phase 1 (Initiate) ──────────────────────────────────────
  /// إرسال البيانات وطلب كود التحقق OTP
  Future<String?> initiateRegister(Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();

    try {
      // إرسال لـ /user/register/initiate
      await ApiService.instance.post('/user/register/initiate', userData);
      return null; // نجاح في إرسال الكود
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Registration: Phase 2 (Verify) ────────────────────────────────────────
  /// التحقق من الكود وتفعيل الحساب
  Future<String?> verifyRegister(String email, String otp) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService.instance.post('/user/register/verify', {
        'email': email.trim().toLowerCase(),
        'otp': otp.trim(),
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _clearPrefs();
    _session = null;
    _statusLoaded = false;
    notifyListeners();
  }

  void updateSession({
    String? name,
    String? imageUrl,
    int? childrenCount,
    String? mobile,
    String? nationalityId,
    String? birthdate,
  }) {
    if (_session == null) return;
    _session = _session!.copyWith(
      name: name,
      imageUrl: imageUrl,
      childrenCount: childrenCount,
      mobile: mobile,
      nationalityId: nationalityId,
      birthdate: birthdate,
    );
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  UserSession _buildSession({
    required SharedPreferences prefs,
    required Map<String, dynamic> profile,
    int childrenCount = 0,
  }) {
    return UserSession(
      userId: prefs.getInt('user_id') ?? profile['userid'] ?? 0,
      role: prefs.getString('role') ?? 'citizen',
      email: profile['email'] ?? '',
      name: profile['fullname'] ?? '',
      mobile: profile['mobile'] ?? '',
      nationalityId: profile['nationalityid'] ?? '',
      birthdate: profile['birthdate'] ?? '',
      imageUrl: profile['imageurl'],
      childrenCount: childrenCount,
    );
  }

  Future<void> _clearPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('role');
    await prefs.remove('user_id');
    await prefs.remove('role');
  }

  // 1. دالة تغيير كلمة المرور
  Future<String?> changePassword(String oldPass, String newPass) async {
    _isLoading = true;
    notifyListeners();
    try {
      await ApiService.instance.put('/user/change-password', {
        'old_password': oldPass,
        'new_password': newPass,
      });
      return null; // نجاح
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. دالة تعطيل الحساب مؤقتاً
  Future<String?> disableAccount(String password) async {
    try {
      await ApiService.instance.postAuth('/user/disable-account', {
        'password': password,
      });
      await logout();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // 3. دالة حذف الحساب نهائياً
  Future<String?> deleteAccount(String password) async {
    try {
      await ApiService.instance.delete('/user/delete-account', body: {
        'password': password,
      });
      await logout();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}