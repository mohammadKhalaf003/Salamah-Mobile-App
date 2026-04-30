import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// Language notifier — holds isArabic state
// ─────────────────────────────────────────────
class LanguageNotifier extends ChangeNotifier {
  bool _isArabic = false;
  bool get isArabic => _isArabic;

  void toggle() {
    _isArabic = !_isArabic;
    notifyListeners();
  }

  void setArabic(bool v) {
    if (_isArabic != v) {
      _isArabic = v;
      notifyListeners();
    }
  }
}

// ─────────────────────────────────────────────
// InheritedWidget wrapper so any widget in
// the tree can read/toggle the language
// ─────────────────────────────────────────────
class LanguageProvider extends InheritedNotifier<LanguageNotifier> {
  const LanguageProvider({
    super.key,
    required LanguageNotifier notifier,
    required super.child,
  }) : super(notifier: notifier);

  static LanguageNotifier of(BuildContext context) {
    final result =
        context.dependOnInheritedWidgetOfExactType<LanguageProvider>();
    assert(result != null, 'No LanguageProvider found in context');
    return result!.notifier!;
  }

  static bool isArabic(BuildContext context) => of(context).isArabic;
}

// ─────────────────────────────────────────────
// All app strings — EN + AR
// ─────────────────────────────────────────────
class S {
  final bool ar;
  const S(this.ar);

  // Helper
  String t(String en, String ar) => this.ar ? ar : en;

  // ── Shared ──────────────────────────────────
  String get appName        => t('SALAMEH', 'سلامة');
  String get appTagline     => t('Emergency Identity & Assistance',
                                  'الهوية الطارئة والمساعدة');
  String get back           => t('Back', 'رجوع');
  String get cancel         => t('Cancel', 'إلغاء');
  String get save           => t('Save', 'حفظ');
  String get submit         => t('Submit', 'إرسال');
  String get next           => t('Next', 'التالي');
  String get verify         => t('Verify', 'تحقق');
  String get resendCode     => t('Resend code', 'إعادة إرسال الرمز');
  String get support        => t('Support', 'الدعم');
  String get privacy        => t('Privacy', 'الخصوصية');
  String get settings       => t('Settings', 'الإعدادات');
  String get copyright      => t('© 2026 SALAMEH System',
                                  '© 2026 نظام سلامة');

  // ── Login page ──────────────────────────────
  String get welcomeBack    => t('Welcome\nback.', 'مرحباً\nبعودتك.');
  String get loginSubtitle  => t('Log in to continue to your account.',
                                  'سجّل دخولك للمتابعة.');
  String get emailLabel     => t('EMAIL ADDRESS', 'البريد الإلكتروني');
  String get emailHint      => t('you@example.com', 'example@example.com');
  String get passwordLabel  => t('PASSWORD', 'كلمة المرور');
  String get passwordHint   => t('••••••••', '••••••••');
  String get forgotPassword => t('Forgot password?', 'نسيت كلمة المرور؟');
  String get loginBtn       => t('Log in', 'تسجيل الدخول');
  String get noAccount      => t("Don't have an account?", 'ليس لديك حساب؟');
  String get signUp         => t('Sign up', 'إنشاء حساب');
 String get fillAllField => t('Please fill all fields.', 'يرجى تعبئة جميع الحقول.');
  // ── Register page ────────────────────────────
  String get createAccount      => t('Create Your\nAccount', 'إنشاء\nحسابك');
  String get registerSubtitle   => t('Join Salameh for secure healthcare management.',
                                      'انضم لسلامة لإدارة رعاية صحية آمنة.');
  String get stepInfo           => t('Info', 'المعلومات');
  String get stepPhone          => t('Phone', 'الهاتف');
  String get stepLogin          => t('Login', 'الدخول');
  String get stepEmail          => t('Email', 'البريد');
  String get basicInfo          => t('Basic Information', 'المعلومات الأساسية');
  String get firstName          => t('FIRST NAME', 'الاسم الأول');
  String get firstNameHint      => t('First name', 'الاسم الأول');
  String get lastName           => t('LAST NAME', 'اسم العائلة');
  String get lastNameHint       => t('Last name', 'اسم العائلة');
  String get birthdate          => t('BIRTHDATE', 'تاريخ الميلاد');
  String get birthdateHint      => t('Select birthdate', 'اختر تاريخ الميلاد');
  String get mobile             => t('MOBILE', 'رقم الجوال');
  String get mobileHint         => t('+962 7X XXX XXXX', '+962 7X XXX XXXX');
  String get nextSendOtp        => t('Next — Send OTP', 'التالي — إرسال الرمز');
  String get verifyPhone        => t('Verify Phone', 'التحقق من الهاتف');
  String get phoneOtpSubtitle   => t('Enter the 6-digit code sent to your mobile number.',
                                      'أدخل الرمز المكوّن من 6 أرقام المرسل إلى هاتفك.');
  String get setLoginDetails    => t('Set Your Login Details', 'تعيين بيانات الدخول');
  String get confirmPassword    => t('CONFIRM PASSWORD', 'تأكيد كلمة المرور');
  String get confirmHint        => t('••••••••', '••••••••');
  String get agreeToTerms       => t('I agree to the ', 'أوافق على ');
  String get termsLink          => t('terms and conditions', 'الشروط والأحكام');
  String get signUpBtn          => t('Sign Up', 'إنشاء الحساب');
  String get verifyEmail        => t('Verify Email', 'التحقق من البريد');
  String get emailOtpSubtitle   => t('Enter the 6-digit code sent to your email address.',
                                      'أدخل الرمز المكوّن من 6 أرقام المرسل إلى بريدك.');
  String get passwordMismatch => t(  'Passwords do not match', 'كلمات المرور غير متطابقة');
  String get nationalId => t('National ID', 'الرقم الوطني');
  // ── Forgot password ──────────────────────────
  String get forgotTitle        => t('Forgot Password', 'نسيت كلمة المرور');
  String get forgotSubtitle     => t('Verify your email, then set a new password.',
                                      'تحقق من بريدك الإلكتروني، ثم عيّن كلمة مرور جديدة.');
  String get stepEmailFP        => t('Email', 'البريد');
  String get stepOtp            => t('OTP', 'الرمز');
  String get stepReset          => t('Reset', 'إعادة التعيين');
  String get enterEmail         => t('Enter your email', 'أدخل بريدك الإلكتروني');
  String get enterCode          => t('Enter the code', 'أدخل الرمز');
  String get otpSentEmail       => t('We sent a one-time password to your email.',
                                      'تم إرسال رمز مؤقت إلى بريدك الإلكتروني.');
  String get newPassword        => t('Create a new password', 'إنشاء كلمة مرور جديدة');
  String get newPasswordLabel   => t('NEW PASSWORD', 'كلمة المرور الجديدة');
  String get newPasswordHint    => t('••••••••', '••••••••');

  // ── Home page ────────────────────────────────
  String get welcomeBackName    => t('Welcome back,', 'مرحباً بعودتك،');
  String get homeSubtitle       => t('Manage your medical information easily and securely.',
                                      'أدر معلوماتك الطبية بسهولة وأمان.');
  String get viewProfile        => t('View Profile', 'عرض الملف');
  String get addChild           => t('+ Add Child', '+ إضافة طفل');
  String get myInformation      => t('My Information', 'معلوماتي');
  String get childrenProfiles   => t('Children Profiles', 'ملفات الأطفال');
  String get addNewChild        => t('Add New Child', 'إضافة طفل جديد');
  String get logOut             => t('Log out', 'تسجيل الخروج');
  String get medicalInfo        => t('Medical Info', 'المعلومات الطبية');
  String get medicalInfoSub     => t('Update your personal and clinical details.',
                                      'حدّث بياناتك الشخصية والسريرية.');
  String get childrenList       => t('Children List', 'قائمة الأطفال');
  String childrenListSub(int n) => t('View $n dependents\' profiles.',
                                          'عرض ملفات $n معالين.');
  String get addChildCard       => t('+ Add Child', '+ إضافة طفل');
  String get addChildSub        => t('Register a new child with Biometric Face ID.',
                                      'سجّل طفلاً جديداً بمعرّف الوجه البيومتري.');
  String get myFaceId           => t('My Face ID', 'معرّف وجهي');
  String get myFaceIdSub        => t('Register your face for emergency recognition.',
                                      'سجّل وجهك للتعرف في حالات الطوارئ.');
  String get quickSummary       => t('Quick Summary', 'ملخص سريع');
  String get emergencyCard      => t('Emergency Card', 'بطاقة الطوارئ');
  String get recentActivity     => t('Recent Activity', 'النشاط الأخير');
  String get nameLabel          => t('Name', 'الاسم');
  String get dependentsLabel    => t('Dependents', 'المعالون');
  String get contactLabel       => t('Contact', 'التواصل');
  String get systemReady        => t('System is ready for Face Recognition',
                                      'النظام جاهز للتعرف على الوجه');
  String childrenRegistered(int n) => t('$n children registered',
                                         '$n أطفال مسجلون');

  // ── Terms page ───────────────────────────────
  String get termsTitle         => t('Terms &\nConditions', 'الشروط\nوالأحكام');
  String get termsSubtitle      => t(
    'These Terms govern your use of the Salameh platform (web & mobile). Please read carefully.',
    'تحكم هذه الشروط استخدامك لمنصة سلامة (ويب وموبايل). يرجى القراءة بعناية.');
  String get lastUpdated        => t('Last Updated', 'آخر تحديث');
  String get version            => t('Version', 'الإصدار');
  String get importantNotice    => t('Important Notice', 'تنبيه مهم');
  String get noticeBody         => t(
    'Salameh supports identity retrieval and emergency assistance workflows. It is not a medical device and does not replace professional medical advice or emergency services.',
    'تدعم سلامة استرداد الهوية وسير عمل المساعدة في الطوارئ. وهي ليست جهازاً طبياً ولا تُغني عن المشورة الطبية المتخصصة أو خدمات الطوارئ.');
  String get tocTitle           => t('Contents', 'المحتويات');

  // ── Settings page ──────────────────────────
  String get settingsTitle       => t('Settings', 'الإعدادات');
  String get languageTitle       => t('Language / اللغة', 'اللغة / Language');
  String get languageSubtitle    => t('Choose your preferred language for the app interface.',
                                      'اختر اللغة المفضلة لواجهة التطبيق.');
  String get securityTitle       => t('Security & Password', 'الأمان وكلمة المرور');
  String get dangerZoneTitle     => t('Danger Zone', 'منطقة الخطر');
  String get currentPassword     => t('CURRENT PASSWORD', 'كلمة المرور الحالية');
  String get settingsNewPassword  => t('NEW PASSWORD', 'كلمة المرور الجديدة');
  String get confirmNewPassword  => t('CONFIRM NEW PASSWORD', 'تأكيد كلمة المرور الجديدة');
  String get passwordHintReq     => t('Min 6 chars, A–Z, 0–9, @#\$',
                                      'الحد الأدنى 6 أحرف، A–Z، 0–9، @#\$');
  String get passwordHintSecurity=> t('Use 6+ characters, uppercase letter, number and symbol (@#\$)',
                                      'استخدم 6+ أحرف، حرف كبير، رقم ورمز (@#\$)');
  String get updateSecurity      => t('Update Security Settings', 'تحديث إعدادات الأمان');
  String get dangerWarning       => t(
    'These actions are permanent. Deleting your account will wipe your biometric Face ID data and all associated medical records.',
    'هذه الإجراءات دائمة. حذف حسابك سيمسح بيانات معرّف وجهك البيومتري وجميع السجلات الطبية المرتبطة.');
  String get deactivateBtn       => t('Temporarily Deactivate Account', 'تعطيل الحساب مؤقتاً');
  String get deleteBtn           => t('Permanently Wipe My Identity', 'مسح هويتي بشكل دائم');
  String get deactivateTitle     => t('Deactivate Account?', 'تعطيل الحساب؟');
  String get deactivateBody      => t(
    'Account hidden until you login again with your National ID.',
    'سيتم إخفاء حسابك حتى تسجل الدخول مجدداً برقمك الوطني.');
  String get deactivateConfirm   => t('Yes, Deactivate', 'نعم، عطّل الحساب');
  String get wipeTitle           => t('Permanently Wipe Identity?', 'مسح الهوية بشكل دائم؟');
  String get wipeBody            => t(
    'This will permanently delete your biometric Face ID data and all medical records. This cannot be undone.',
    'سيؤدي هذا إلى حذف بيانات معرّف وجهك البيومتري وجميع السجلات الطبية بشكل دائم. لا يمكن التراجع.');
  String get settingsConfirmPass  => t('CONFIRM YOUR PASSWORD', 'أدخل كلمة مرورك للتأكيد');
  String get wipeBtn             => t('Wipe Everything', 'امسح كل شيء');
  String get enterCurrentPass    => t('Enter your current password.', 'أدخل كلمة مرورك الحالية.');
  String get enterPassToConfirm  => t('Enter your password to confirm.', 'أدخل كلمة مرورك للتأكيد.');
  String get passUpdated         => t('Password updated successfully.', 'تم تحديث كلمة المرور بنجاح.');
  String get passMismatch        => t('New passwords do not match.', 'كلمتا المرور الجديدتان غير متطابقتين.');
  String get passWeak            => t('Password needs 6+ chars, uppercase, number & symbol (@#\$).',
                                      'كلمة المرور تحتاج 6+ أحرف، حرف كبير، رقم ورمز (@#\$).');
  String get salamehFooter       => t('SALAMEH — Secure Medical Identity System',
                                      'سلامة — نظام الهوية الطبية الآمنة');

  // ── Add Diagnosis page ──────────────────────
  String get diagPageTitle          => t('Add Diagnosis', 'إضافة تشخيص');
  String get diagChiefTitle         => t('Chief Complaint & Severity', 'الشكوى الرئيسية والخطورة');
  String get diagChiefLabel         => t('CHIEF COMPLAINT', 'الشكوى الرئيسية');
  String get diagChiefHint          => t('Main reason for emergency call...', 'السبب الرئيسي لاستدعاء الطوارئ...');
  String get diagSeverityLabel      => t('PATIENT SEVERITY', 'خطورة المريض');
  String get diagConsciousLabel     => t('LEVEL OF CONSCIOUSNESS', 'مستوى الوعي');
  String get diagVitalsTitle        => t('Vital Signs on Arrival', 'العلامات الحيوية عند الوصول');
  String get diagBpLabel            => t('BLOOD PRESSURE', 'ضغط الدم');
  String get diagPulseLabel         => t('PULSE RATE', 'معدل النبض');
  String get diagRrLabel            => t('RESP. RATE', 'معدل التنفس');
  String get diagTempLabel          => t('TEMPERATURE', 'درجة الحرارة');
  String get diagSpo2Label          => t('SpO2', 'تشبع الأكسجين');
  String get diagGcsLabel           => t('GCS SCORE', 'نقاط GCS');
  String get diagClinicalTitle      => t('Clinical Assessment', 'التقييم السريري');
  String get diagSymptomsLabel      => t('SYMPTOMS & FINDINGS', 'الأعراض والنتائج');
  String get diagSymptomsHint       => t('Describe observed symptoms, physical findings...', 'صف الأعراض الملاحظة والنتائج الجسدية...');
  String get diagMechanismLabel     => t('MECHANISM OF INJURY / ILLNESS', 'آلية الإصابة / المرض');
  String get diagMechanismHint      => t('e.g. Fall from height, RTA, chest pain onset...', 'مثال: سقوط من ارتفاع، حادث سير، بداية ألم صدر...');
  String get diagPrelimLabel        => t('PRELIMINARY DIAGNOSIS *', 'التشخيص المبدئي *');
  String get diagPrelimHint         => t('e.g. Acute MI, Fracture R tibia, Hypertensive crisis...', 'مثال: احتشاء حاد، كسر قصبة، أزمة ارتفاع ضغط...');
  String get diagTreatTitle         => t('Pre-Hospital Treatment', 'العلاج قبل المستشفى');
  String get diagInterventions      => t('INTERVENTIONS PERFORMED', 'التدخلات المُنفَّذة');
  String get diagCpr                => t('CPR Performed', 'تم إجراء الإنعاش');
  String get diagOxygen             => t('Oxygen Administered', 'تم إعطاء الأكسجين');
  String get diagDefibrillator      => t('Defibrillator Used', 'تم استخدام المزيل');
  String get diagIvAccess           => t('IV Access Established', 'تم تأسيس وصول وريدي');
  String get diagSplint             => t('Splint Applied', 'تم تطبيق الجبيرة');
  String get diagWound              => t('Wound Dressed', 'تم تضميد الجرح');
  String get diagMedsLabel          => t('MEDICATIONS GIVEN', 'الأدوية المُعطاة');
  String get diagMedsHint           => t('e.g. Aspirin 300mg PO, Morphine 5mg IV...', 'مثال: أسبرين 300ملغ، مورفين 5ملغ وريدي...');
  String get diagIvLabel            => t('IV ACCESS & FLUIDS', 'الوصول الوريدي والسوائل');
  String get diagIvHint             => t('e.g. 18G right AC, NS 500ml running...', 'مثال: كانيولا 18G يمين، محلول ملحي 500مل...');
  String get diagRespLabel          => t('TREATMENT RESPONSE', 'استجابة للعلاج');
  String get diagRespHint           => t('How did the patient respond to treatment...', 'كيف استجاب المريض للعلاج...');
  String get diagHandoverTitle      => t('Hospital Handover', 'تسليم المستشفى');
  String get diagTransportLabel     => t('TRANSPORT MODE', 'وسيلة النقل');
  String get diagHandoverLabel      => t('HANDOVER NOTES FOR HOSPITAL TEAM', 'ملاحظات التسليم للفريق الطبي');
  String get diagHandoverHint       => t('SBAR format: Situation, Background, Assessment, Recommendation...', 'صيغة SBAR: الوضع، الخلفية، التقييم، التوصية...');
  String get diagAllergyReminder    => t('⚠️ ALLERGY REMINDER: Patient is allergic to', '⚠️ تنبيه حساسية: المريض لديه حساسية من');
  String get diagAllergyNote        => t('Inform receiving team immediately.', 'أبلغ الفريق المستقبل فوراً.');
  String get diagSendBtn            => t('Send', 'إرسال');
  String get diagSavedTitle         => t('Diagnosis Saved!', 'تم حفظ التشخيص!');
  String get diagSentMsg1           => t('The diagnosis for', 'تم إرسال تشخيص');
  String get diagSentMsg2           => t('has been sent to', 'إلى');
  String get diagSentMsg3           => t('successfully.', 'بنجاح.');
  String get diagBackBtn            => t('Back to Patient Report', 'العودة لتقرير المريض');
  String get diagSelectHospital     => t('Select Destination Hospital', 'اختر المستشفى المستقبِل');
  String get diagAmmanHospitals     => t('Amman', 'عمّان');
  String get diagHospitalsCount     => t('hospitals', 'مستشفى');
  String get diagSelectContinue     => t('Select a hospital to continue', 'اختر مستشفى للمتابعة');
  String get diagSendTo             => t('Send to', 'أرسل إلى');
  String get diagChiefRequired      => t('Chief complaint is required.', 'الشكوى الرئيسية مطلوبة.');
  String get diagDiagRequired       => t('Preliminary diagnosis is required.', 'التشخيص المبدئي مطلوب.');
  List<String> get diagSeverityItems {
    if (ar) return ['حرج', 'شديد', 'متوسط', 'بسيط'];
    return ['Critical', 'Severe', 'Moderate', 'Minor'];
  }
  List<String> get diagConsciousItems {
    if (ar) return ['متنبه', 'استجابة لفظية', 'استجابة لألم', 'لا استجابة'];
    return ['Alert', 'Verbal Response', 'Pain Response', 'Unresponsive'];
  }
  List<String> get diagTransportItems {
    if (ar) return ['سيارة إسعاف', 'مروحية إسعاف', 'نقل مريض', 'جاء مشياً'];
    return ['Ambulance', 'Air Ambulance', 'Patient Transfer', 'Walk-in'];
  }

  // ── Add Child page ──────────────────────────
  String get addChildNavTitle       => t('Register Dependent', 'تسجيل تابع');
  String get addChildNavSubtitle    => t('Face ID + Medical Profile', 'معرّف الوجه + الملف الطبي');
  String get addChildPhotoReady     => t('Photo Ready', 'الصورة جاهزة');
  String get addChildNoPhoto        => t('No Photo', 'لا توجد صورة');
  String get addChildHeroTitle      => t('Register New Dependent', 'تسجيل تابع جديد');
  String get addChildHeroSubtitle   => t('Provide a face photo and medical details for emergency ID.',
                                         'أضف صورة للوجه والبيانات الطبية لنظام التعرف في الطوارئ.');
  String get addChildFacePhotoLabel => t('Face Photo *', 'صورة الوجه *');
  String get addChildCaptured       => t('Captured', 'تم التصوير');
  String get addChildPhotoHint      => t('A clear face photo is required for the AI Emergency System.',
                                         'صورة واضحة للوجه مطلوبة لنظام الذكاء الاصطناعي للطوارئ.');
  String get addChildPhotoCaptured  => t('Face photo captured', 'تم التقاط صورة الوجه');
  String get addChildNoPhotoYet     => t('No photo yet', 'لا توجد صورة بعد');
  String get addChildLiveCamera     => t('Live Camera', 'الكاميرا المباشرة');
  String get addChildUploadPhoto    => t('Upload Photo', 'رفع صورة');
  String get addChildRetake         => t('Retake', 'إعادة التصوير');
  String get addChildStartingCamera => t('Starting camera...', 'جارٍ تشغيل الكاميرا...');
  String get addChildCancel         => t('Cancel', 'إلغاء');
  String get addChildPersonalInfo   => t('Personal Information', 'المعلومات الشخصية');
  String get addChildFullName       => t('FULL NAME *', 'الاسم الكامل *');
  String get addChildAsInPassport   => t('As in Passport', 'كما في جواز السفر');
  String get addChildNationalId     => t('NATIONAL ID / PASSPORT *', 'الرقم الوطني / جواز السفر *');
  String get addChildEmail          => t('EMAIL (OPTIONAL)', 'البريد الإلكتروني (اختياري)');
  String get addChildEmailHint      => t('Personal email if available', 'البريد الشخصي إن وجد');
  String get addChildMobile         => t('MOBILE (OPTIONAL)', 'الجوال (اختياري)');
  String get addChildMobileHint     => t('Personal mobile if available', 'رقم الجوال الشخصي إن وجد');
  String get addChildGender         => t('GENDER', 'الجنس');
  List<String> get addChildGenderItems {
    if (ar) return ['ذكر', 'أنثى'];
    return ['Male', 'Female'];
  }
  String get addChildDob            => t('DATE OF BIRTH *', 'تاريخ الميلاد *');
  String get addChildSelectDate     => t('Select date', 'اختر تاريخاً');
  String get addChildNationality    => t('NATIONALITY', 'الجنسية');
  String get addChildBloodType      => t('BLOOD TYPE *', 'فصيلة الدم *');
  String get addChildSelectBloodType=> t('Select blood type', 'اختر فصيلة الدم');
  String get addChildAddress        => t('HOME ADDRESS', 'العنوان');
  String get addChildAddressHint    => t('City, Street, Building...', 'المدينة، الشارع، المبنى...');
  String get addChildMedicalInfo    => t('Medical Information', 'المعلومات الطبية');
  String get addChildAllergies      => t('ALLERGIES', 'الحساسية');
  String get addChildAllergiesHint  => t('e.g. Penicillin, Nuts', 'مثال: بنسلين، مكسرات');
  String get addChildChronic        => t('CHRONIC DISEASES', 'الأمراض المزمنة');
  String get addChildChronicHint    => t('e.g. Diabetes, Asthma', 'مثال: السكري، الربو');
  String get addChildMalignant      => t('MALIGNANT HISTORY', 'التاريخ المرضي الخبيث');
  String get addChildNone           => t('None', 'لا يوجد');
  String get addChildEmergency      => t('EMERGENCY CONTACT *', 'جهة الاتصال في الطوارئ *');
  String get addChildNotes          => t('NOTES (VISIBLE TO PARAMEDICS)', 'ملاحظات (مرئية للمسعفين)');
  String get addChildNotesHint      => t('Any special medical instructions...', 'أي تعليمات طبية خاصة...');
  String get addChildRegisterBtn    => t('Register & Secure Profile', 'تسجيل وتأمين الملف');
  String get addChildSuccessTitle   => t('Child Registered!', 'تم تسجيل التابع!');
  String get addChildSuccessMsg     => t('has been registered and Face ID encoded.', 'تم تسجيله وتشفير معرّف وجهه.');
  String get addChildDone           => t('Done', 'تم');
  String get addChildErrPhoto       => t('A face photo is required.', 'صورة الوجه مطلوبة.');
  String get addChildErrName        => t('Full name is required.', 'الاسم الكامل مطلوب.');
  String get addChildErrId          => t('National ID is required.', 'الرقم الوطني مطلوب.');
  String get addChildErrDob         => t('Date of birth is required.', 'تاريخ الميلاد مطلوب.');
  String get addChildErrBlood       => t('Blood type is required.', 'فصيلة الدم مطلوبة.');
  String get addChildErrEmergency   => t('Emergency contact is required.', 'جهة الاتصال في الطوارئ مطلوبة.');
  String get addChildErrAge         => t('Parent must be at least 15 years older than the child.',
                                         'يجب أن يكون الوالد أكبر من الطفل بـ 15 سنة على الأقل.');
  String get addChildErrCamera      => t('Camera access denied.', 'تم رفض الوصول للكاميرا.');
  String get addChildErrCapture     => t('Failed to capture photo.', 'فشل التقاط الصورة.');
  String get addChildErrGallery     => t('Could not open gallery.', 'تعذّر فتح المعرض.');

  // ── View Child page ─────────────────────────
  String get viewChildNavTitle    => t('Family Profiles', 'ملفات الأسرة');
  String get viewChildDepSingle   => t('dependent', 'تابع');
  String get viewChildDepPlural   => t('dependents', 'تابعون');
  String get viewChildAdd         => t('Add', 'إضافة');
  String get viewChildYrs         => t('yrs', 'سنة');
  String get viewChildNoFaceId    => t('No Face ID', 'لا يوجد معرّف وجه');
  String get viewChildAllergy     => t('ALLERGY', 'حساسية');
  String get viewChildViewProfile => t('View Profile', 'عرض الملف');
  String get viewChildEmptyTitle  => t('No Dependents Found', 'لا يوجد تابعون');
  String get viewChildEmptySubtitle => t(
    'Start by adding your family members to secure their medical access.',
    'ابدأ بإضافة أفراد عائلتك لتأمين وصولهم الطبي.');
  String get viewChildAddFirst    => t('+ Add First Dependent', '+ أضف أول تابع');
  String get viewChildLoading     => t('Loading family profiles...', 'جارٍ تحميل ملفات الأسرة...');

  // ── Face ID page ────────────────────────────
  String get faceIdNavTitle       => t('My Face ID', 'معرّف وجهي');
  String get faceIdNavSubtitle    => t('Biometric Registration', 'التسجيل البيومتري');
  String get faceIdCaptured       => t('Captured', 'تم التصوير');
  String get faceIdScanning       => t('Scanning', 'جارٍ المسح');
  String get faceIdStepPosition   => t('Position', 'الوضعية');
  String get faceIdStepCapture    => t('Capture', 'التقاط');
  String get faceIdStepRegister   => t('Register', 'تسجيل');
  String get faceIdStartingCamera => t('Starting camera...', 'جارٍ تشغيل الكاميرا...');
  String get faceIdLookStraight   => t('Look straight ahead', 'انظر مباشرة إلى الأمام');
  String get faceIdCapturedTitle  => t('Face Captured Successfully', 'تم التقاط الوجه بنجاح');
  String get faceIdSetupTitle     => t('Face ID Setup', 'إعداد معرّف الوجه');
  String get faceIdCaptureFace    => t('Capture Face', 'التقاط الوجه');
  String get faceIdSwitchCamera   => t('Switch Camera', 'تبديل الكاميرا');
  String get faceIdRegisterBtn    => t('Register Face ID', 'تسجيل معرّف الوجه');
  String get faceIdRetake         => t('Retake Photo', 'إعادة التصوير');
  String get faceIdTipsTitle      => t('Tips for best results', 'نصائح للحصول على أفضل النتائج');
  String get faceIdTip1           => t('Face a well-lit area', 'اجلس في مكان جيد الإضاءة');
  String get faceIdTip2           => t('Look directly at the camera', 'انظر مباشرة إلى الكاميرا');
  String get faceIdTip3           => t('Keep a neutral expression', 'حافظ على تعبير محايد');
  String get faceIdTip4           => t('Hold the phone at eye level', 'أمسك الهاتف على مستوى العينين');
  String get faceIdSuccessTitle   => t('Face ID Registered!', 'تم تسجيل معرّف الوجه!');
  String get faceIdSuccessMsg     => t('Your face has been securely registered for emergency recognition.',
                                       'تم تسجيل وجهك بأمان للتعرف عليك في حالات الطوارئ.');
  String get faceIdDone           => t('Done', 'تم');
  String get faceIdHintPosition   => t('Position your face inside the oval', 'ضع وجهك داخل البيضاوي');
  String get faceIdHintHold       => t('Hold still...', 'لا تتحرك...');
  String get faceIdHintCaptured   => t('Great! Your face has been captured.', 'ممتاز! تم التقاط وجهك.');
  String get faceIdHintRegistering=> t('Registering Face ID...', 'جارٍ تسجيل معرّف الوجه...');
  String get faceIdHintDenied     => t('Camera access denied. Please enable permissions.',
                                       'تم رفض الوصول للكاميرا. يرجى تفعيل الأذونات.');
  String get faceIdHintFailed     => t('Capture failed. Try again.', 'فشل الالتقاط. حاول مجدداً.');
  String get faceIdErrNoImage     => t('No image captured. Please try again.',
                                       'لم يتم التقاط صورة. يرجى المحاولة مجدداً.');

  // ── Face ID Page ─────────────────────────────
  String get faceIdTitle     => t('My Face ID', 'معرّف الوجه');
  String get faceIdSub       => t('Biometric Registration', 'التسجيل البيومتري');
  String get positionFace    => t('Position your face inside the oval', 'ضع وجهك داخل الإطار البيضاوي');
  String get holdStill       => t('Hold still...', 'ثبت الموبايل قليلاً...');
  String get faceCaptured    => t('Great! Your face has been captured.', 'ممتاز! تم التقاط الوجه بنجاح.');
  String get captureBtn      => t('Capture Face', 'التقاط الوجه');
  String get uploadGallery   => t('Upload from Gallery', 'رفع من المعرض');
  String get switchCamera    => t('Switch Camera', 'تبديل الكاميرا');
  String get retakePhoto     => t('Retake Photo', 'إعادة الالتقاط');
  String get registeringFace => t('Registering Face ID...', 'جاري تسجيل بصمة الوجه...');
  String get faceRegistered  => t('Face ID Registered!', 'تم تسجيل بصمة الوجه!');
  String get secureNotice    => t('Your face has been securely registered.', 'تم تسجيل بصمتك بنجاح لاستخدامها في حالات الطوارئ.');
  String get tipLight        => t('Face a well-lit area', 'تواجد في مكان إضاءته جيدة');
  String get tipDirect       => t('Look directly at the camera', 'انظر مباشرة إلى الكاميرا');
  String get tipNeutral      => t('Keep a neutral expression', 'حافظ على تعابير وجه هادئة');
  String get tipLevel        => t('Hold the phone at eye level', 'اجعل الهاتف بمستوى عينيك');

  // ── View/Edit Profile page ──────────────────
  String get profileNavPersonal   => t('Medical Profile', 'الملف الطبي');
  String get profileNavChild      => t('Dependent Profile', 'ملف التابع');
  String get profileEditing       => t('Editing', 'تعديل');
  String get profileSecured       => t('Secured', 'محمي');
  String get profileYourProfile   => t('Your Profile', 'ملفك الشخصي');
  String get profileAllergicTo    => t('Allergic to', 'لديه حساسية من');
  String get profilePersonalInfo  => t('Personal Information', 'المعلومات الشخصية');
  String get profileFullName      => t('FULL NAME', 'الاسم الكامل');
  String get profileNationalId    => t('NATIONAL ID / PASSPORT', 'الرقم الوطني / جواز السفر');
  String get profileNatIdHint     => t('10-digit ID', 'رقم مكون من 10 أرقام');
  String get profileEmail         => t('EMAIL ADDRESS', 'البريد الإلكتروني');
  String get profileMobile        => t('MOBILE NUMBER', 'رقم الجوال');
  String get profileGender        => t('GENDER', 'الجنس');
  List<String> get profileGenderItems {
    if (ar) return ['ذكر', 'أنثى'];
    return ['Male', 'Female'];
  }
  String get profileSelect        => t('Select', 'اختر');
  String get profileNationality   => t('NATIONALITY', 'الجنسية');
  String get profileBloodType     => t('BLOOD TYPE', 'فصيلة الدم');
  String get profileUnknown       => t('Unknown', 'غير معروف');
  String get profileAddress       => t('HOME ADDRESS', 'العنوان');
  String get profileEmergency     => t('EMERGENCY CONTACT', 'جهة الاتصال في الطوارئ');
  String get profileEmergencyHint => t('Name & phone number', 'الاسم ورقم الهاتف');
  String get profileMedicalInfo   => t('Medical Information', 'المعلومات الطبية');
  String get profileChronic       => t('CHRONIC DISEASES', 'الأمراض المزمنة');
  String get profileAllergies     => t('ALLERGIES', 'الحساسية');
  String get profileMalignant     => t('MALIGNANT DISEASES', 'الأمراض الخبيثة');
  String get profileNotes         => t('NOTES (VISIBLE TO PARAMEDICS)', 'ملاحظات (مرئية للمسعفين)');
  String get profileSelectDate    => t('Select date', 'اختر تاريخاً');
  String get profileEditBtn       => t('Edit Information', 'تعديل المعلومات');
  String get profileSaveBtn       => t('Save All Changes', 'حفظ جميع التغييرات');
  String get profileSaving        => t('Saving...', 'جارٍ الحفظ...');
  String get profileCancel        => t('Cancel', 'إلغاء');
  String get profileDeleteBtn     => t('Delete Record Permanently', 'حذف السجل بشكل دائم');
  String get profileDeleteTitle   => t('Delete Record?', 'حذف السجل؟');
  String get profileDeleteBody1   => t('This will permanently remove', 'سيؤدي هذا إلى إزالة');
  String get profileDeleteBody2   => t("'s Face ID and medical records.", " ومعرّف وجهه وسجلاته الطبية بشكل دائم.");
  String get profileYesDelete     => t('Yes, Delete', 'نعم، احذف');
  String get profileSuccessTitle  => t('Information Secured!', 'تم تأمين المعلومات!');
  String get profileSuccessMsg    => t('Your profile has been updated successfully.',
                                       'تم تحديث ملفك الشخصي بنجاح.');
  String get profileDone          => t('Done', 'تم');
  String get profileErrName       => t('Full name is required.', 'الاسم الكامل مطلوب.');
  String get profileErrNatId      => t('National ID must be exactly 10 digits.', 'الرقم الوطني يجب أن يكون 10 أرقام.');
  String get profileErrEmergency  => t('Emergency contact must differ from your mobile.', 'جهة الطوارئ يجب أن تختلف عن رقمك.');

  // ── Terms page ──────────────────────────────
  String get noticeText1    => t('Salameh supports identity retrieval and emergency assistance workflows. It is ', 'سلامة يدعم استرجاع الهوية وسير عمل المساعدة الطارئة. إنه ');
  String get noticeTextBold => t('not a medical device', 'ليس جهازاً طبياً');
  String get noticeText2    => t(' and does not replace professional medical advice or emergency services.', ' ولا يحل محل المشورة الطبية المتخصصة أو خدمات الطوارئ.');
  String get noticeBullet1  => t('If life is at risk, call local emergency services immediately.', 'إذا كانت الحياة في خطر، اتصل بخدمات الطوارئ المحلية فوراً.');
  String get noticeBullet2  => t('Accuracy may vary depending on image quality and conditions.', 'قد تتفاوت الدقة حسب جودة الصورة والظروف.');
  String get termsS1Title   => t('1. Acceptance of Terms', '١. قبول الشروط');
  String get termsS2Title   => t('2. About Salameh', '٢. حول سلامة');
  String get termsS3Title   => t('3. Eligibility & Accounts', '٣. الأهلية والحسابات');
  String get termsS4Title   => t('4. Consent & Authorized Use', '٤. الموافقة والاستخدام المرخص');
  String get termsS5Title   => t('5. Biometric & Sensitive Data', '٥. البيانات البيومترية والحساسة');
  String get termsS6Title   => t('6. Emergency Use Disclaimer', '٦. إخلاء مسؤولية الاستخدام الطارئ');
  String get termsS7Title   => t('7. Accuracy & Limitations', '٧. الدقة والقيود');
  String get termsS8Title   => t('8. Acceptable Use', '٨. الاستخدام المقبول');
  String get termsS9Title   => t('9. Intellectual Property', '٩. الملكية الفكرية');
  String get termsS10Title  => t('10. Privacy & Data Handling', '١٠. الخصوصية ومعالجة البيانات');
  String get termsS11Title  => t('11. Security', '١١. الأمان');
  String get termsS12Title  => t('12. Suspension & Termination', '١٢. التعليق والإنهاء');
  String get termsS13Title  => t('13. Limitation of Liability', '١٣. تحديد المسؤولية');
  String get termsS14Title  => t('14. Governing Law', '١٤. القانون الحاكم');
  String get termsS15Title  => t('15. Contact', '١٥. التواصل');
  String get termsContactCompany => t('Company', 'الشركة');
  String get termsContactEmail   => t('Email', 'البريد الإلكتروني');
  String get termsContactAddress => t('Address', 'العنوان');
  String get termsS1Body => t('By accessing or using Salameh (the "Service"), you agree to these Terms & Conditions ("Terms"). If you do not agree, do not use the Service.', 'باستخدامك لسلامة ("الخدمة")، فإنك توافق على هذه الشروط والأحكام. إذا لم توافق، فلا تستخدم الخدمة.');
  String get termsS2Body1 => t('Salameh is designed to help authorized users retrieve identity-related information and display emergency-relevant profile data to support faster assistance workflows.', 'صُمِّم سلامة لمساعدة المستخدمين المرخصين على استرجاع معلومات الهوية وعرض بيانات الملف الطارئ لدعم سير العمل.');
  String get termsS2Note  => t('The Service may include face/biometric matching features used only for identification assistance and account features (subject to your consent and applicable law).', 'قد تتضمن الخدمة ميزات مطابقة الوجه/البيومترية المستخدمة فقط للمساعدة في التعرف على الهوية (بموافقتك والقانون المعمول به).');
  String get termsS3B1 => t('You must be at least 18 years old, or have guardian consent where legally required.', 'يجب أن تكون قد بلغت 18 عاماً على الأقل، أو أن تحصل على موافقة ولي الأمر.');
  String get termsS3B2 => t('You are responsible for all activity under your account and for keeping credentials secure.', 'أنت مسؤول عن جميع الأنشطة التي تتم عبر حسابك وعن الحفاظ على أمان بيانات الاعتماد.');
  String get termsS3B3 => t('You agree to provide accurate information and keep it updated.', 'توافق على تقديم معلومات دقيقة والحفاظ على تحديثها.');
  String get termsS4Body => t('You may only use Salameh in authorized scenarios. You agree that:', 'لا يجوز لك استخدام سلامة إلا في السيناريوهات المرخصة. أنت توافق على:');
  String get termsS4B1 => t("You will not scan, upload, or process anyone's data without proper legal authority or consent.", 'لن تقوم بمسح أو رفع أو معالجة بيانات أي شخص دون سلطة قانونية مناسبة أو موافقة.');
  String get termsS4B2 => t('If you are an organization, you will ensure your staff are trained and authorized.', 'إذا كنت منظمة، فستضمن تدريب موظفيك وحصولهم على التفويض اللازم.');
  String get termsS4B3 => t('You will comply with all applicable privacy, data protection, and medical confidentiality rules.', 'ستلتزم بجميع قواعد الخصوصية وحماية البيانات والسرية الطبية المعمول بها.');
  String get termsS5Body => t('Salameh may process biometric identifiers (e.g., face templates) and sensitive data (e.g., medical notes, allergies) if you choose to provide them.', 'قد تعالج سلامة معرّفات بيومترية (مثل قوالب الوجه) وبيانات حساسة (مثل الملاحظات الطبية والحساسية) إذا اخترت تقديمها.');
  String get termsS5Callout => t('What you agree to', 'ما توافق عليه');
  String get termsS5B1 => t('Biometric processing occurs only with your explicit consent (or as permitted by law for emergency response).', 'تتم معالجة البيانات البيومترية فقط بموافقتك الصريحة (أو كما يسمح القانون في حالات الطوارئ).');
  String get termsS5B2 => t('You understand biometric matching is probabilistic and may produce false matches or misses.', 'تفهم أن المطابقة البيومترية احتمالية وقد تنتج تطابقات خاطئة.');
  String get termsS5B3 => t('You can request deletion of your biometric data as described in the Privacy section.', 'يمكنك طلب حذف بياناتك البيومترية كما هو موضح في قسم الخصوصية.');
  String get termsS6Body => t('Salameh is intended to assist — not replace — professional judgment. In emergencies:', 'سلامة مصمم للمساعدة — لا لاستبدال — الحكم المهني. في حالات الطوارئ:');
  String get termsS6B1 => t('Always follow official emergency protocols.', 'اتبع دائماً بروتوكولات الطوارئ الرسمية.');
  String get termsS6B2 => t('Do not delay medical care while waiting for identification results.', 'لا تؤخر الرعاية الطبية أثناء انتظار نتائج التعرف على الهوية.');
  String get termsS6B3 => t('Displayed information may be incomplete or outdated.', 'قد تكون المعلومات المعروضة غير مكتملة أو قديمة.');
  String get termsS7Body => t('The Service may use AI/ML technologies. Results depend on many factors such as lighting, camera quality, and occlusion. We do not guarantee that:', 'قد تستخدم الخدمة تقنيات الذكاء الاصطناعي. تعتمد النتائج على عوامل عديدة. لا نضمن:');
  String get termsS7B1 => t('a match will be found,', 'أنه سيتم العثور على تطابق،');
  String get termsS7B2 => t('a match is correct, or', 'أن التطابق صحيح، أو');
  String get termsS7B3 => t('the displayed information is current.', 'أن المعلومات المعروضة محدثة.');
  String get termsS7Note => t('You agree to verify identity and critical medical information through appropriate procedures when required.', 'توافق على التحقق من الهوية والمعلومات الطبية الحيوية عبر الإجراءات المناسبة عند الحاجة.');
  String get termsS8Body => t('You must not:', 'يجب عليك عدم:');
  String get termsS8B1 => t('Use the Service for surveillance, harassment, discrimination, or unlawful profiling.', 'استخدام الخدمة للمراقبة أو التحرش أو التمييز أو التنميط غير القانوني.');
  String get termsS8B2 => t('Attempt to bypass security, rate limits, or access controls.', 'محاولة تجاوز الأمان أو حدود المعدل أو ضوابط الوصول.');
  String get termsS8B3 => t('Upload malicious files or attempt reverse engineering of the Service.', 'رفع ملفات ضارة أو محاولة الهندسة العكسية للخدمة.');
  String get termsS8B4 => t('Use the Service in a way that violates the rights of others.', 'استخدام الخدمة بطريقة تنتهك حقوق الآخرين.');
  String get termsS9Body => t('Salameh, its logos, UI, code, and content are owned by the development team and protected by applicable intellectual property laws. You receive a limited, non-exclusive, non-transferable license to use the Service according to these Terms.', 'سلامة وشعاراته وواجهته وكوده ومحتواه مملوكة لفريق التطوير ومحمية بقوانين الملكية الفكرية. تحصل على ترخيص محدود وغير حصري وغير قابل للتحويل.');
  String get termsS10Body => t('Your use of Salameh is also governed by our Privacy Policy. In general:', 'يخضع استخدامك لسلامة أيضاً لسياسة الخصوصية الخاصة بنا. بشكل عام:');
  String get termsS10B1 => t('We collect only data needed to provide and improve the Service.', 'نجمع فقط البيانات اللازمة لتقديم الخدمة وتحسينها.');
  String get termsS10B2 => t('We may store identity data, audit logs, and emergency profile details as configured by the user/organization.', 'قد نخزن بيانات الهوية وسجلات التدقيق وتفاصيل الملف الطارئ كما هو مُعدَّ من قِبل المستخدم/المنظمة.');
  String get termsS10B3 => t('We may use third-party services as necessary to operate the platform.', 'قد نستخدم خدمات طرف ثالث حسب الضرورة لتشغيل المنصة.');
  String get termsS10Callout => t('Data deletion requests', 'طلبات حذف البيانات');
  String get termsS10B4 => t('You may request deletion of your account and associated data by contacting us. Some data may be retained if required for legal, security, or compliance reasons.', 'يمكنك طلب حذف حسابك والبيانات المرتبطة به عن طريق التواصل معنا. قد يتم الاحتفاظ ببعض البيانات لأسباب قانونية أو أمنية.');
  String get termsS11Body => t('We implement reasonable technical and organizational measures to protect the Service. However, no system is 100% secure. You agree to:', 'نتخذ تدابير تقنية وتنظيمية معقولة لحماية الخدمة. ومع ذلك، لا يوجد نظام آمن بنسبة 100٪. توافق على:');
  String get termsS11B1 => t('Use strong passwords and keep credentials confidential.', 'استخدام كلمات مرور قوية والحفاظ على سرية بيانات الاعتماد.');
  String get termsS11B2 => t('Notify us immediately if you suspect unauthorized access.', 'إخطارنا فوراً إذا كنت تشك في وصول غير مصرح به.');
  String get termsS11B3 => t("Follow your organization's security policies if you are using Salameh through an institution.", 'اتبع سياسات الأمان الخاصة بمؤسستك إذا كنت تستخدم سلامة عبر مؤسسة.');
  String get termsS12Body => t('We may suspend or terminate your access if you violate these Terms, misuse biometric features, or create risk to users. Upon termination, your right to use the Service ends immediately.', 'يجوز لنا تعليق أو إنهاء وصولك إذا انتهكت هذه الشروط أو أسأت استخدام الميزات البيومترية. عند الإنهاء، ينتهي حقك في استخدام الخدمة فوراً.');
  String get termsS13Body => t('To the maximum extent permitted by law, Salameh and its team are not liable for any indirect, incidental, or consequential damages arising from use of the Service.', 'إلى أقصى حد يسمح به القانون، لا يتحمل سلامة وفريقه أي مسؤولية عن الأضرار غير المباشرة أو العرضية الناجمة عن استخدام الخدمة.');
  String get termsS13Note => t('The Service is provided on an "as is" and "as available" basis, without warranties of any kind.', 'تُقدَّم الخدمة على أساس "كما هي" و"كما هي متاحة" دون أي ضمانات.');
  String get termsS14Body => t('These Terms are governed by the laws of Jordan, without regard to conflict of law principles. Any disputes will be handled by the competent courts.', 'تخضع هذه الشروط لقوانين الأردن. سيتم الفصل في أي نزاعات من قِبل المحاكم المختصة.');
  String get termsS15Body => t('If you have any questions about these Terms, contact us:', 'إذا كان لديك أي أسئلة حول هذه الشروط، تواصل معنا:');

  // ── Governorate picker strings ──────────────
  String get diagSelectGov       => t('Select Governorate', 'اختر المحافظة');
  String get diagSelectGovEn     => t('Select Governorate', 'Select Governorate');
  String get diagGovInJordan     => t('governorates in Jordan', 'محافظة في الأردن');
  String get diagSelected        => t('Selected', 'تم الاختيار');
  String get diagSelectedEn      => t('Selected', 'Selected');
  String get diagSelectContinueEn=> t('Select a hospital to continue', 'Select a hospital to continue');
  String get diagSendToEn        => t('Send to', 'Send to');

  // TOC items
  List<String> get tocItems => ar ? [
    'قبول الشروط',
    'عن سلامة',
    'الأهلية والحسابات',
    'الموافقة والاستخدام المصرح',
    'البيانات البيومترية والحساسة',
    'إخلاء مسؤولية الاستخدام في الطوارئ',
    'الدقة والقيود',
    'الاستخدام المقبول',
    'الملكية الفكرية',
    'الخصوصية ومعالجة البيانات',
    'الأمان',
    'التعليق والإنهاء',
    'تحديد المسؤولية',
    'القانون الحاكم',
    'التواصل',
  ] : [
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
}

// ─────────────────────────────────────────────
// Convenience extension on BuildContext
// ─────────────────────────────────────────────
extension LangContext on BuildContext {
  bool get isArabic => LanguageProvider.isArabic(this);
  S get s => S(isArabic);
  void toggleLanguage() => LanguageProvider.of(this).toggle();
  LanguageNotifier get lang => LanguageProvider.of(this);
}