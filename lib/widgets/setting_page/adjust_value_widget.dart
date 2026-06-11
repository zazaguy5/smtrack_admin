import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/widgets/detail_page/detail_widgets.dart';

Widget buildMqttStatusWidget({required bool? mqttConected, required num temp, required num humi, required num tempAdj, required num humiAdj, VoidCallback? onTempAdjTap, VoidCallback? onHumiAdjTap}) {
  if (mqttConected == null) {
    return buildStatusCard(icon: Icons.wifi_find_rounded, iconColor: primaryColor, title: 'กำลังเชื่อมต่อ...', subtitle: 'กรุณารอสักครู่', trailing: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
  }
  if (mqttConected == false) {
    return buildStatusCard(icon: Icons.wifi_off_rounded, iconColor: Colors.redAccent, title: 'เชื่อมต่อไม่สำเร็จ', subtitle: 'ไม่สามารถดึงค่าอุณหภูมิได้');
  }

  final humiAdjusted = (int.parse(humiAdj.toStringAsFixed(0)) + humi).toStringAsFixed(0);
  return Column(children: [
    buildValueCard(
      leftLabel: 'อุณหภูมิจริง',
      leftValue: '${temp.toStringAsFixed(2)} °C',
      rightLabel: 'ปรับแล้ว (Adj. ${tempAdj.toStringAsFixed(2)}°)',
      rightValue: '${(double.parse(tempAdj.toString()) + temp).toStringAsFixed(2)} °C',
      color: primaryColor,
      onTap: onTempAdjTap,
    ),
    const SizedBox(height: 12),
    buildValueCard(
      leftLabel: 'ความชื้นจริง',
      leftValue: '${humi.toStringAsFixed(0)} %',
      rightLabel: 'ปรับแล้ว (Adj. ${humiAdj.toStringAsFixed(0)}%)',
      rightValue: '$humiAdjusted %',
      color: Colors.teal,
      onTap: onHumiAdjTap, 
    ),
    const SizedBox(height: 20),
  ]);
}

Widget buildStatusCard({required IconData icon, required Color iconColor, required String title, required String subtitle, Widget? trailing}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Container(width: 44, height: 44, decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: iconColor, size: 22)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ])),
        if (trailing != null) trailing,
      ],
    ),
  );
}

Widget buildValueCard({required String leftLabel, required String leftValue, required String rightLabel, required String rightValue, required Color color, VoidCallback? onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        border: Border.all(color: onTap != null ? color.withValues(alpha: 0.5) : color.withValues(alpha: 0.25)), // ✅ border เข้มขึ้นถ้า tappable
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(leftLabel, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
          const SizedBox(height: 4),
          Text(leftValue, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        ])),
        Container(width: 1, height: 40, color: color.withValues(alpha: 0.2)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text(rightLabel, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.tune_rounded, size: 14, color: color.withValues(alpha: 0.6)), // ✅ hint icon
            ],
          ]),
          const SizedBox(height: 4),
          Text(rightValue, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
        ])),
      ]),
    ),
  );
}

Widget buildSectionCard({required String title, required IconData icon, required Color iconColor, required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: iconColor)),
      ]),
      const SizedBox(height: 12),
      ...children,
    ]),
  );
}

Widget buildFormField({required String label, required TextEditingController controller, required String? Function(String?) validator, bool isHumi = false}) {
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
    const SizedBox(height: 4),
    TextFormField(
      controller: controller,
      validator: validator,
      decoration: decorationTxtField(),
      keyboardType: isHumi ? const TextInputType.numberWithOptions(signed: false, decimal: false) : const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: isHumi ? [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)] : [_RangeInputFormatter()],
    ),
  ]);
}

Widget buildAdjButton({required String label, required String value, required VoidCallback onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Column(children: [
      Text(label, style: TextStyle(fontSize: 14, color: Color.fromRGBO(78, 78, 78, 1))),
      const SizedBox(height: 4),
      Container(
        width: 70, height: 48,
        decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.08), border: Border.all(color: primaryColor.withValues(alpha: 0.3)), borderRadius: BorderRadius.circular(10)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.tune_rounded, size: 16, color: primaryColor),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor)),
        ]),
      ),
    ]),
  );
}

String? validateNum(String? value) {
  if (value == null || value.isEmpty) return 'กรุณากรอกค่า';
  final n = double.tryParse(value);
  if (n == null) return 'ตัวเลขเท่านั้น';
  if (n < -40) return 'ขั้นต่ำ -40';
  if (n > 120) return 'สูงสุด 120';
  return null;
}

String? validateHumi(String? value) {
  if (value == null || value.isEmpty) return 'กรุณากรอกค่า';
  final n = int.tryParse(value);
  if (n == null) return 'ตัวเลขเท่านั้น';
  if (n < 0) return 'ขั้นต่ำ 0';
  if (n > 100) return 'สูงสุด 100';
  return null;
}

class _RangeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue newVal) {
    final text = newVal.text;
    if (text.isEmpty || text == '-') return newVal;

    final regex = RegExp(r'^-?\d{0,3}(\.\d{0,2})?$');
    if (regex.hasMatch(text)) return newVal;
    return old;
  }
}