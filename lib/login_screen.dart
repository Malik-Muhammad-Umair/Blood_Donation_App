import 'package:flutter/material.dart';
import 'package:BloodDonation/register_screen.dart';

import 'auth/auth_service.dart';
import 'home.dart';

const Color _red = Color(0xFFC62828);
const Color _dark = Color(0xFF171620);
const Color _cream = Color(0xFFF8F6F1);

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginForm();
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await authService.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Home()),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.black45, size: 20),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: border(const Color(0xFFE8E4DC)),
      focusedBorder: border(_dark),
      errorBorder: border(Colors.red),
      focusedErrorBorder: border(Colors.red),
    );
  }

  // Top dark part: title and blood bag
  Widget _top() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'Sign In',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Give blood,\nsave a life',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Blood bag fills up
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1800),
            curve: Curves.easeInOut,
            builder: (context, fill, _) => Center(
              child: CustomPaint(
                size: const Size(260, 140),
                painter: _BloodBagPainter(fill),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Bottom cream card with the form
  Widget _sheet() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
      decoration: const BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.all(Radius.circular(30)),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: _dark,
                    ),
                  ),
                ),
                Icon(Icons.favorite, color: _red, size: 16),
                SizedBox(width: 4),
                Text(
                  'Save lives',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Sign in to request blood and help donors save lives.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.black),
              decoration: _decoration('Email address', Icons.email_outlined),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Email cannot be empty';
                }
                if (!value.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: _hidePassword,
              style: const TextStyle(color: Colors.black),
              decoration: _decoration(
                'Password',
                Icons.lock_outline,
                suffix: IconButton(
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: Colors.grey,
                  ),
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _dark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: _login,
                child: const Text(
                  'Sign In',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Don\'t have an account?',
                  style: TextStyle(color: Colors.black87),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Register',
                    style: TextStyle(color: _red, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    _top(),
                    Expanded(child: _sheet()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Blood bag with heartbeat line
class _BloodBagPainter extends CustomPainter {
  final double level;
  _BloodBagPainter(this.level);

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // heartbeat line behind the bag
    canvas.drawPath(
      Path()
        ..moveTo(0, 70)
        ..lineTo(40, 70)
        ..lineTo(52, 46)
        ..lineTo(66, 98)
        ..lineTo(78, 70)
        ..lineTo(182, 70)
        ..lineTo(194, 46)
        ..lineTo(208, 98)
        ..lineTo(220, 70)
        ..lineTo(260, 70),
      line(const Color(0x99FF5252), 3),
    );

    // hanger
    canvas.drawCircle(const Offset(130, 9), 7, line(Colors.white70, 3));

    final bag = RRect.fromRectAndRadius(
      const Rect.fromLTWH(92, 18, 76, 100),
      const Radius.circular(20),
    );
    canvas.drawRRect(bag, Paint()..color = const Color(0xFFF3E9EA));

    // blood rising inside the bag
    canvas.save();
    canvas.clipRRect(bag);
    final top = 118 - 72 * level;
    canvas.drawPath(
      Path()
        ..moveTo(92, top)
        ..quadraticBezierTo(111, top - 7, 130, top)
        ..quadraticBezierTo(149, top + 7, 168, top)
        ..lineTo(168, 118)
        ..lineTo(92, 118)
        ..close(),
      Paint()..color = _red,
    );
    canvas.restore();
    canvas.drawRRect(bag, line(Colors.white, 3));

    // label with blood drop
    canvas.drawCircle(const Offset(130, 68), 19, Paint()..color = Colors.white);
    canvas.drawPath(
      Path()
        ..moveTo(130, 55)
        ..cubicTo(136, 63, 140, 68, 140, 72)
        ..cubicTo(140, 85, 120, 85, 120, 72)
        ..cubicTo(120, 68, 124, 63, 130, 55)
        ..close(),
      Paint()..color = _red,
    );

    // tube
    canvas.drawPath(
      Path()
        ..moveTo(130, 118)
        ..cubicTo(130, 144, 172, 140, 184, 126),
      line(_red, 4),
    );
  }

  @override
  bool shouldRepaint(covariant _BloodBagPainter old) => old.level != level;
}