import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/auth_provider.dart';
import 'features/auth/login_page.dart';
import 'features/user/user_home_page.dart';
import 'shared/app_language.dart';

import 'dart:math' as math;
import 'package:provider/provider.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  final lang = LanguageNotifier();
  final auth = AuthProvider();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: lang),
      ],
      child: LanguageProvider(
        notifier: lang,          
        child: _AppRoot(lang: lang),
      ),
    ),
  );
}


class _AppRoot extends StatelessWidget {
  final LanguageNotifier lang;
  const _AppRoot({required this.lang});

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<LanguageNotifier>().isArabic;

    return MaterialApp(
      title: 'SALAMEH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      builder: (ctx, child) {

        return LanguageProvider(
          notifier: lang,
          child: Directionality(
            textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
        );
      },
      home: const SplashPage(),
    );
  }
}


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

    blob(Offset(w * .85 + math.sin(t * math.pi * 2) * 18,
                h * .12 + math.cos(t * math.pi * 2) * 12),
        w * .55, const Color(0xFFFFD4B8), .70);

    blob(Offset(w * .10 + math.cos(t * math.pi * 2 + 1.3) * 14,
                h * .80 + math.sin(t * math.pi * 2 + 1.3) * 18),
        w * .60, const Color(0xFFB8D8FF), .65);

    blob(Offset(w * .18 + math.sin(t * math.pi * 2 + 2.1) * 10,
                h * .32 + math.cos(t * math.pi * 2 + 2.1) * 14),
        w * .30, const Color(0xFFD4CCFF), .45);
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}


class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with TickerProviderStateMixin {

  late final AnimationController _bgCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _fadeOutCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _nameFade;
  late final Animation<Offset>  _nameSlide;
  late final Animation<double> _tagFade;
  late final Animation<double> _dotScale;
  late final Animation<double> _pageOut;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))..repeat();

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl,
            curve: const Interval(0.0, 0.7, curve: Curves.elasticOut)));

    _logoFade = CurvedAnimation(parent: _logoCtrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut));

    _nameFade = CurvedAnimation(parent: _logoCtrl,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOut));

    _nameSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _logoCtrl,
            curve: const Interval(0.35, 0.80, curve: Curves.easeOutCubic)));

    _tagFade = CurvedAnimation(parent: _logoCtrl,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut));

    _dotScale = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _logoCtrl,
            curve: const Interval(0.6, 1.0, curve: Curves.elasticOut)));

    _fadeOutCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _pageOut = CurvedAnimation(parent: _fadeOutCtrl, curve: Curves.easeIn);

    _start();
  }

  Future<void> _start() async {
    await _logoCtrl.forward();
    await _fadeOutCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 2600));
    
    if (!mounted) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final isLoggedIn = await auth.tryAutoLogin();

    if (!mounted) return;
      Navigator.pushReplacement(
    context,
    PageRouteBuilder(
      pageBuilder: (context, _, __) => isLoggedIn 
          ? const HomePage() 
          : const LoginPage(),    
      transitionDuration: Duration.zero, 
    ),
  );
    
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _logoCtrl.dispose();
    _fadeOutCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge([_bgCtrl, _logoCtrl, _fadeOutCtrl]),
        builder: (context, child) => FadeTransition(
          opacity: Tween<double>(begin: 1.0, end: 0.0).animate(_pageOut),
          child: Stack(children: [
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
                painter: _BgPainter(_bgCtrl.value),
                size: Size.infinite),
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ScaleTransition(
                  scale: _logoScale,
                  child: FadeTransition(
                    opacity: _logoFade,
                    child: Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6A2B),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6A2B).withOpacity(.45),
                            blurRadius: 40, offset: const Offset(0, 16)),
                          BoxShadow(
                            color: const Color(0xFFFF6A2B).withOpacity(.15),
                            blurRadius: 80, offset: const Offset(0, 30)),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text('S', style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 48)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SlideTransition(
                  position: _nameSlide,
                  child: FadeTransition(
                    opacity: _nameFade,
                    child: const Text('SALAMEH', style: TextStyle(
                        color: Color(0xFF1A3A5C),
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 7.0)),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _tagFade,
                  child: const Text('Emergency Identity & Assistance',
                      style: TextStyle(
                          color: Color(0xFF4A7BA8),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.4)),
                ),
                const SizedBox(height: 36),
                ScaleTransition(
                  scale: _dotScale,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _PulsingDot(
                        color: const Color(0xFFFF6A2B),
                        delay: Duration(milliseconds: i * 160)),
                    )),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}


class _PulsingDot extends StatefulWidget {
  final Color color;
  final Duration delay;
  const _PulsingDot({required this.color, required this.delay});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _anim = Tween<double>(begin: .35, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 6, height: 6,
        decoration: BoxDecoration(
            color: widget.color, shape: BoxShape.circle)),
    );
  }
}