import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';

class AppVersion extends StatelessWidget {
  const AppVersion({super.key});

  @override
  Widget build(BuildContext context) {
    // ลิงก์ + เวอร์ชัน
    final year = DateTime.now().year;
    return Column(
      children: [
        Text('Version: 1.0.1', style: TextStyle(color: Color.fromRGBO(81, 112, 255, 1), fontSize: 16, fontWeight: FontWeight.w400)),
        const SizedBox(height: 6),
        Text('ลิขสิทธิ์โดย R&D Development ปี $year ', style: TextStyle(color: textColor1, fontSize: 14, fontWeight: FontWeight.w400)),
        const SizedBox(height: 20),
      ],
    );
  }
}