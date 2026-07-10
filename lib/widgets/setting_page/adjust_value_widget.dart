import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';

Widget buildMqttStatusWidget({required bool? mqttConected, required bool isTempAdj, required bool isHumiAdj, required num temp, required num humi, required num tempAdj, required num humiAdj, VoidCallback? onTempAdjTap, VoidCallback? onHumiAdjTap}) {
  if (mqttConected == null) {
    return buildStatusCard(icon: Icons.wifi_find_rounded, iconColor: primaryColor, title: 'กำลังเชื่อมต่อ...', subtitle: 'กรุณารอสักครู่', trailing: const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
  }
  if (mqttConected == false) {
    return buildStatusCard(icon: Icons.wifi_off_rounded, iconColor: Colors.redAccent, title: 'เชื่อมต่อไม่สำเร็จ', subtitle: 'ไม่สามารถดึงค่าอุณหภูมิได้');
  }

  double humiAdjusted = isHumiAdj ? double.parse(humi.toString()) + double.parse(humiAdj.toString()) : double.parse(humi.toString());
  if (humiAdjusted > 100) {
    humiAdjusted = 100;
  }
  double tempAdjusted = isTempAdj ? double.parse(temp.toString()) + double.parse(tempAdj.toString()) : double.parse(temp.toString());
  return Column(children: [
    buildValueCard(
      leftLabel: 'อุณหภูมิจริง',
      leftValue: '${temp.toStringAsFixed(2)} °C',
      rightLabel: 'หลังชดเชย',
      rightValue: '${tempAdjusted.toStringAsFixed(2)} °C',
      onTap: onTempAdjTap,
      color: primaryColor
    ),
    const SizedBox(height: 12),
    buildValueCard(
      leftLabel: 'ความชื้นจริง',
      leftValue: '${humi.toStringAsFixed(2)} %',
      rightLabel: 'หลังชดเชย',
      rightValue: '${humiAdjusted.toStringAsFixed(2)} %',
      onTap: onHumiAdjTap,
      color: Colors.teal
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

Widget buildValueCard({required String leftLabel, required String leftValue, required String rightLabel, required String rightValue, required GestureTapCallback? onTap, required Color color}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.05),
      border: Border.all(color: color.withValues(alpha: 0.5)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(leftLabel, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                const SizedBox(height: 4),
                Text(leftValue, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
              ],
            ),

            Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Colors.black87),

            InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rightLabel, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                  Text(rightValue, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
                ],
              ),
            ),
          ],
        ),
      ]
    ),
  );
}

Widget buildSectionCard({required String title, required IconData icon, required Color iconColor, required List<Widget> children}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(14)),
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