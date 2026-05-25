import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';

// สร้าง Widget หัวข้อใหญ่
Widget buildMainTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 8),
    child: Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor)),
  );
}

// สร้าง Widget หัวข้อย่อย
Widget buildSubTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 8),
    child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor))
  );
}

Widget buildSectionCard({required String title, required List<Widget> children, Widget? trailing}) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade200)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.08), borderRadius: const BorderRadius.vertical(top: Radius.circular(12))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: primaryColor)),
                ? trailing,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    ),
  );
}

// การตั้งค่าเป็นแถว
Widget buildRowSetting({ required IconData icon, required String title, required Widget trailing,}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Icon(icon, color: primaryColor, size: 30),
      const SizedBox(width: 16),
      Expanded(child: Text(title, style: TextStyle(color: Color.fromRGBO(78, 78, 78, 1), fontSize: 19, fontWeight: FontWeight.w500))),
      trailing,
    ],
  );
}

Widget timePicker(BuildContext context, TimeOfDay? time, Function(TimeOfDay?) onPicked) {
  return GestureDetector(
    onTap: () async {
      final picked = await _selectTime(context, time ?? TimeOfDay(hour: 0, minute: 0));
      if (!context.mounted) return;
      onPicked(picked);
    },
    child: Row(
      children: [
        Text(
          time != null ? '${time.hour.toString().padLeft(2, '0')}.${time.minute.toString().padLeft(2, '0')} น.' : 'OFF',
          style: TextStyle(color: primaryColor, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Icon(Icons.arrow_drop_down, color: primaryColor, size: 25),
      ],
    ),
  );
}

// เลือกตัวเวลา
Future<TimeOfDay?> _selectTime(BuildContext context, TimeOfDay time) async {
  DateTime now = DateTime.now();
  DateTime selectedDateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);

  return await showDialog<TimeOfDay>(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: SizedBox(
          height: 300,
          child: Column(
            children: [
              Padding(padding: const EdgeInsets.all(16), child: Text("เลือกเวลา", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor))),
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(brightness: Brightness.light),
                  child: DefaultTextStyle(
                    style: TextStyle(color: primaryColor, fontSize: 22),
                    child: CupertinoTimerPicker(
                      mode: CupertinoTimerPickerMode.hm,
                      initialTimerDuration: Duration(hours: selectedDateTime.hour, minutes: selectedDateTime.minute),
                      minuteInterval: 10,
                      onTimerDurationChanged: (Duration newDuration) => selectedDateTime = DateTime(now.year, now.month, now.day, newDuration.inHours, newDuration.inMinutes % 60),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(child: Text("ยกเลิก", style: TextStyle(color: boxColorDark)), onPressed: () => Navigator.of(context).pop(null)),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: secondaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: const Text("ตกลง", style: TextStyle(color: Colors.white)),
                    onPressed: () => Navigator.of(context).pop(TimeOfDay(hour: selectedDateTime.hour, minute: selectedDateTime.minute)),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    },
  );
}