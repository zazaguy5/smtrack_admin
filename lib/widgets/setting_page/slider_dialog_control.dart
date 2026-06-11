import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/widgets/setting_page/value_control.dart';

Future<double?> showSliderDialog(BuildContext context, {required double value, required double min, required double max, required String title, String unit = '°C'}) async {
  double tempValue = value;
  bool isTemp = unit == '°C';
  return showDialog<double>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                Text('เลื่อนเพื่อปรับค่า Adjust', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                const SizedBox(height: 20),
                // ── แทน Row ตัวเลข ──
                GestureDetector(
                  onTap: () async {
                    final controller = TextEditingController(
                      text: isTemp? formatInitial(tempValue) : tempValue.toStringAsFixed(2)
                    );
                    final result = await showDialog<double>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        title: const Text('พิมพ์ค่า', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        content: TextField(
                          controller: controller,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
                          decoration: InputDecoration(
                            suffixText: unit,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: primaryColor),
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, null),
                            child: Text('ยกเลิก', style: TextStyle(color: Colors.grey.shade500)),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              final parsed = double.tryParse(controller.text);
                              if (parsed != null) {
                                Navigator.pop(context, parsed.clamp(min, max));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('ตกลง', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                    if (result != null) setDialogState(() => tempValue = result);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        isTemp ? tempValue.toStringAsFixed(2) : tempValue.toStringAsFixed(0),
                        style: TextStyle(fontSize: 48, fontWeight: FontWeight.w600, color: primaryColor),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(unit, style: TextStyle(fontSize: 18, color: Colors.grey.shade400)),
                      ),
                      // hint ว่ากดได้
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10, left: 4),
                        child: Icon(Icons.edit_rounded, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(min.toStringAsFixed(0), style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                    Expanded(
                      child: Slider(
                        value: tempValue,
                        min: min,
                        max: max,
                        divisions: (max - min).toInt(),
                        activeColor: primaryColor,
                        inactiveColor: Colors.grey.shade200,
                        onChanged: (v) => setDialogState(() => tempValue = v),
                      ),
                    ),
                    Text(max.toStringAsFixed(0), style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
                  ],
                ),
                const SizedBox(height: 20),
                ValueControl(
                  value: tempValue,
                  isTemp: isTemp,
                  minus: isTemp
                      ? () => setDialogState(() { if (tempValue > min) tempValue = (tempValue - 0.1).clamp(min, max); })
                      : () => setDialogState(() { if (tempValue > min) tempValue = (tempValue - 1).clamp(min, max); }),
                  add: isTemp
                      ? () => setDialogState(() { if (tempValue < max) tempValue = (tempValue + 0.1).clamp(min, max); })
                      : () => setDialogState(() { if (tempValue < max) tempValue = (tempValue + 1).clamp(min, max); }),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: Text('ยกเลิก', style: TextStyle(color: Colors.grey.shade500)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, tempValue),
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text('ตกลง', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      );
    },
  );
}

String formatInitial(double v) {
  if (v == v.truncate()) return v.toInt().toString();
  return v.toStringAsFixed(2);
}