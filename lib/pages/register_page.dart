import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/widgets/app_version.dart';
import 'package:smtrack_admin/widgets/register_page/input.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;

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
                    mainAxisSize: MainAxisSize.max,
                    children: [

                      // ── Header ──
                      ClipPath(
                        clipper: _HeaderClipper(),
                        child: Container(
                          height: screen.height * 0.26,
                          width: screen.width,
                          color: primaryColor,
                          child: Stack(
                            children: [
                              // ── Back button ──
                              Positioned(
                                top: 12,
                                left: 8,
                                child: IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                                ),
                              ),
                              // ── Title ──
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(width: double.infinity),
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                                    ),
                                    child: const Icon(Icons.person_add_rounded, color: Colors.white, size: 28),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'สมัครบัญชี',
                                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 0.3),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'กรุณากรอกข้อมูลเพื่อสมัครใช้งาน',
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // ── Form Card ──
                      Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
                        width: math.min(400, screen.width * 0.9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6)),
                          ],
                        ),
                        child: const RegisterForm(),
                      ),

                      // ── Login link ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('มีบัญชีอยู่แล้ว?', style: Theme.of(context).textTheme.labelLarge!.copyWith(color: textColor1)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(' เข้าสู่ระบบ', style: TextStyle(fontSize: 14, color: orangeColor, fontWeight: FontWeight.w600)),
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