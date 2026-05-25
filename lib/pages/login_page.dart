import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/widgets/login_page/input.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                      // ส่วนหัว
                      Container(
                        height: MediaQuery.of(context).size.height * 0.30,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [primaryColor, const Color.fromARGB(255, 139, 180, 255)],
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 70, left: 40),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('เข้าสู่ระบบ', style: Theme.of(context).textTheme.headlineLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 20),
                              Text('กรุณาเข้าสู่ระบบเพื่อดำเนินการต่อ', style: Theme.of(context).textTheme.titleMedium!.copyWith(color: Colors.white)),
                            ],
                          ),
                        ),
                      ),

                      // ฟอร์ม
                      Container(
                        padding: const EdgeInsets.all(25),
                        margin: const EdgeInsets.symmetric(vertical: 30),
                        width: math.min(400, MediaQuery.of(context).size.width * 0.9),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(181, 181, 181, 0.5), 
                              blurRadius: 4, 
                              offset: Offset(4, 8)
                            ), 
                            BoxShadow(
                              color: Color.fromRGBO(181, 181, 181, 0.5), 
                              blurRadius: 2, 
                              offset: Offset(-4, 8)
                            )
                          ],
                        ),
                        child: const LoginForm(),
                      ),

                      const Spacer(), // ดัน footer ไปด้านล่าง
                      // ลิงก์ + เวอร์ชัน
                      Column(
                        children: [
                          Text('Version: 1.0.1', style: TextStyle(color: Color.fromRGBO(81, 112, 255, 1), fontSize: 16, fontWeight: FontWeight.w400)),
                          const SizedBox(height: 6),
                          Text('ลิขสิทธิ์โดย R&D Development ปี 2026 ', style: TextStyle(color: textColor1, fontSize: 14, fontWeight: FontWeight.w400, fontFamily: 'Roboto')),
                          const SizedBox(height: 20),
                        ],
                      ),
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
