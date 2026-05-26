import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/pages/register_page.dart';
import 'package:smtrack_admin/widgets/app_version.dart';
import 'package:smtrack_admin/widgets/login_page/input.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // ── Header ──
                      ClipPath(
                        clipper: _HeaderClipper(),
                        child: Container(
                          height: screenHeight * 0.30,
                          width: double.infinity,
                          color: primaryColor,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                                ),
                                child: const Icon(Icons.thermostat_rounded, color: Colors.white, size: 34),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'SMTrack Admin',
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 0.4),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'ระบบติดตามอุณหภูมิตู้เก็บยา',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ── Form Card ──
                      Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                        width: math.min(400, screenWidth * 0.9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6)),
                          ],
                        ),
                        child: const LoginForm(),
                      ),

                      // ── Register ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('ยังไม่มีบัญชี?', style: Theme.of(context).textTheme.labelLarge!.copyWith(color: textColor1)),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterPage())),
                            child: Text(' สร้างบัญชี', style: TextStyle(fontSize: 14, color: orangeColor, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),

                      const Spacer(),
                      AppVersion(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2, size.height + 30, // control point โค้งลง
      size.width, size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_HeaderClipper old) => false;
}