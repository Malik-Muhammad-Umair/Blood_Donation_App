import 'dart:async';
import 'dart:math' as math;
import 'package:BloodDonation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home.dart';

// import 'home.dart';
// import 'login.dart'; // apni login file ka naam yahan likhein

const kRed = Color(0xFFC62828);
const kDarkRed = Color(0xFF8E0000);
const kText = Color(0xFF263238);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: "https://epsbdsdlectadbsktjng.supabase.co",
    publishableKey: "sb_publishable_OyosvK9-rxVkAVAYkwEwww_RBBE9YpI",
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: kRed,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: kRed, primary: kRed),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro;
  late final AnimationController _wave;
  late final AnimationController _fillCtrl;
  late final Animation<double> _level;
  Timer? _timer;

  static const _groups = ['A+', 'B+', 'O+', 'AB+', 'O-'];

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _fillCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
    )..forward();

    _level = CurvedAnimation(parent: _fillCtrl, curve: Curves.easeInOutCubic);

    // 5 second baad agli screen
    _timer = Timer(const Duration(seconds: 5), _goNext);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    _wave.dispose();
    _fillCtrl.dispose();
    super.dispose();
  }

  Animation<double> _stagger(double begin, double end) => CurvedAnimation(
    parent: _intro,
    curve: Interval(begin, end, curve: Curves.easeOutCubic),
  );

  Widget _reveal(Animation<double> a, Widget child) {
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  void _goNext() {
    if (!mounted) return;

    final loggedIn = Supabase.instance.client.auth.currentSession != null;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => loggedIn ? Home() : LoginScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFFFF1F2), Color(0xFFFFD9DC)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Blood drop filling with waves
                _reveal(
                  _stagger(0.0, 0.5),
                  SizedBox(
                    width: 200,
                    height: 250,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _DropPainter(_wave, _level),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: AnimatedBuilder(
                            animation: _level,
                            builder: (_, __) => Text(
                              "${(_level.value * 100).round()}%",
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                _reveal(
                  _stagger(0.2, 0.6),
                  const Text(
                    "Blood Donation",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                      color: kRed,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                _reveal(
                  _stagger(0.3, 0.7),
                  Text(
                    "Donate Blood, Save Lives",
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 0.4,
                      color: kText.withValues(alpha: 0.8),
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // Blood group badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_groups.length, (i) {
                    final pop = CurvedAnimation(
                      parent: _intro,
                      curve: Interval(
                        0.4 + i * 0.07,
                        0.7 + i * 0.07,
                        curve: Curves.elasticOut,
                      ),
                    );
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ScaleTransition(
                        scale: pop,
                        child: _GroupBadge(label: _groups[i]),
                      ),
                    );
                  }),
                ),

                const Spacer(flex: 3),

                _reveal(
                  _stagger(0.75, 1.0),
                  Text(
                    "Every donation can save up to 3 lives",
                    style: TextStyle(
                      fontSize: 13,
                      color: kText.withValues(alpha: 0.6),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Blood group badge ----------------

class _GroupBadge extends StatelessWidget {
  final String label;
  const _GroupBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      width: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: kRed.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: kRed.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: kRed,
        ),
      ),
    );
  }
}

// ---------------- Drop painter ----------------

class _DropPainter extends CustomPainter {
  final Animation<double> wave;
  final Animation<double> level;

  _DropPainter(this.wave, this.level)
      : super(repaint: Listenable.merge([wave, level]));

  Path _dropPath(Size s) {
    final w = s.width;
    final h = s.height;
    final p = Path();
    p.moveTo(w / 2, 0);
    p.cubicTo(w * 0.5, h * 0.15, w * 0.95, h * 0.45, w * 0.95, h * 0.65);
    p.arcToPoint(
      Offset(w * 0.05, h * 0.65),
      radius: Radius.circular(w * 0.45),
      clockwise: true,
    );
    p.cubicTo(w * 0.05, h * 0.45, w * 0.5, h * 0.15, w / 2, 0);
    p.close();
    return p;
  }

  Path _wavePath(Size s, double phase, double amp, double top) {
    final path = Path()..moveTo(0, top);
    for (double x = 0; x <= s.width; x += 2) {
      final y = top + math.sin((x / s.width) * 2 * math.pi + phase) * amp;
      path.lineTo(x, y);
    }
    path.lineTo(s.width, s.height);
    path.lineTo(0, s.height);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final drop = _dropPath(size);

    // soft shadow
    canvas.drawShadow(drop, kRed.withValues(alpha: 0.5), 14, false);

    // empty drop
    canvas.drawPath(drop, Paint()..color = const Color(0xFFFFE3E5));

    // liquid
    canvas.save();
    canvas.clipPath(drop);

    final top = size.height * (1 - level.value * 0.85);
    final phase = wave.value * 2 * math.pi;

    canvas.drawPath(
      _wavePath(size, phase + 1.5, 7, top),
      Paint()..color = const Color(0xFFE53935).withValues(alpha: 0.55),
    );
    canvas.drawPath(
      _wavePath(size, phase, 9, top + 4),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE53935), kDarkRed],
        ).createShader(Offset.zero & size),
    );

    canvas.restore();

    // shine
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.22, size.height * 0.55)
        ..quadraticBezierTo(
          size.width * 0.2,
          size.height * 0.68,
          size.width * 0.3,
          size.height * 0.78,
        ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.55),
    );

    // outline
    canvas.drawPath(
      drop,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = kRed,
    );
  }

  @override
  bool shouldRepaint(covariant _DropPainter old) => false;
}