import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/setting_page/app_setting/setting_sub_widget.dart';

class ReportSetting extends StatefulWidget {
  final Probe probe;
  const ReportSetting({super.key, required this.probe});

  @override
  State<ReportSetting> createState() => _ReportSettingState();
}

class _ReportSettingState extends State<ReportSetting> {
  bool firstTime = false;
  bool secondTime = false;
  bool thirdTime = false;

  @override
  void initState() {
    super.initState();
    final p = widget.probe;
    final isDairyNoti = p.firstDay == "ALL" && p.secondDay == "ALL" && p.thirdDay == "ALL";
    firstTime = p.firstTime != "OFF";
    secondTime = p.secondTime != "OFF";
    thirdTime = p.thirdTime != "OFF";

    TimeOfDay? parseTime(String? t) {
      if (t == null || t.toUpperCase() == "OFF" || t.isEmpty) return null;
      return TimeOfDay(
        hour: int.parse(t.substring(0, 2)),
        minute: int.parse(t.substring(2, 4)),
      );
    }

    final t1 = parseTime(p.firstTime);
    final t2 = parseTime(p.secondTime);
    final t3 = parseTime(p.thirdTime);

    context.read<ProbeSettingBloc>().add(SetValues(
      isDairyNoti: isDairyNoti,
      firstDay: p.firstDay,
      secondDay: p.secondDay,
      thirdDay: p.thirdDay,
      firstTime:  t1,
      secondTime: t2,
      thirdTime:  t3
    ));
  }

  @override
  Widget build(BuildContext context) {
    List<String> days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN', 'OFF'];

    return BlocBuilder<ProbeSettingBloc, ProbeSettingState>(
      builder: (context, state) {
        final isDairyNoti = state.isDairyNoti;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            buildMainTitle('📄 ตั้งค่ารีพอร์ตอัตโนมัติ'),
            const SizedBox(height: 5),

            buildSectionCard(
              title: 'วันที่ส่งรีพอร์ต',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ทุกวัน', style: TextStyle(fontSize: 14, color: primaryColor)),
                  const SizedBox(width: 8),
                  CustomSwitch(
                    value: isDairyNoti,
                    onChanged: (value) {
                      context.read<ProbeSettingBloc>().add(SetValues(
                        isDairyNoti: value,
                        firstDay: value ? "ALL" : "MON",
                        secondDay: value ? "ALL" : "TUE",
                        thirdDay: value ? "ALL" : "WED",
                      ));
                    },
                    inactiveColor: Colors.grey.shade400,
                    thumbColor: Colors.white,
                    activeColor: secondaryColor,
                  ),
                ],
              ),
              children: [
                _buildDayRow(
                  context,
                  label: 'วันแรก',
                  day: state.firstDay,
                  days: days,
                  isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(firstDay: v)),
                ),
                const Divider(height: 20),
                _buildDayRow(
                  context,
                  label: 'วันที่สอง',
                  day: state.secondDay,
                  days: days,
                  isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(secondDay: v)),
                ),
                const Divider(height: 20),
                _buildDayRow(
                  context,
                  label: 'วันที่สาม',
                  day: state.thirdDay,
                  days: days,
                  isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(thirdDay: v)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            buildSectionCard(
              title: 'เวลาที่ส่งรีพอร์ต',
              children: [
                _buildTimeRow(
                  context,
                  label: 'เวลาที่หนึ่ง',
                  time: state.firstTime,
                  isSwitch: firstTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(firstTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      firstTime = value;
                      print("is First time: $firstTime");
                    });
                  },
                ),
                const Divider(height: 20),
                _buildTimeRow(
                  context,
                  label: 'เวลาที่สอง',
                  time: state.secondTime,
                  isSwitch: secondTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(secondTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      secondTime = value;
                      print("is second time: $secondTime");
                    });
                  },
                ),
                const Divider(height: 20),
                _buildTimeRow(
                  context,
                  label: 'เวลาที่สาม',
                  time: state.thirdTime,
                  isSwitch: thirdTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(thirdTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      thirdTime = value;
                      print("is third time: $thirdTime");
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20)
          ],
        );
      },
    );
  }

  Widget _buildDayRow(BuildContext context, {required String label, required String day, required List<String> days, required bool isDairyNoti, required ValueChanged<String?> onChanged}) {
    return SizedBox(
    height: 30,
      child: Row(
        children: [
          Icon(Icons.calendar_month, color: primaryColor, size: 26),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(color: Color(0xFF4E4E4E), fontSize: 16, fontWeight: FontWeight.w500))),
          if (isDairyNoti)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: secondaryColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
              child: Text('ทุกวัน', style: TextStyle(color: secondaryColor, fontWeight: FontWeight.bold, fontSize: 14))
            )
          else
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: day,
                isDense: true,
                focusColor: Colors.transparent,
                alignment: Alignment.centerRight,
                items: days.map((v) => DropdownMenuItem<String>(
                  value: v,
                  child: Text(v, style: TextStyle(color: primaryColor, fontWeight: FontWeight.w500, fontSize: 16)),
                )).toList(),
                onChanged: onChanged,
                dropdownColor: Colors.white,
                icon: Icon(Icons.arrow_drop_down_outlined, color: primaryColor, size: 25),
                style: const TextStyle(fontSize: 16),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeRow(BuildContext context, {required String label, required TimeOfDay? time, required bool isSwitch, required ValueChanged<TimeOfDay?> onChanged, required void Function(bool) onSwichted}) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Icon(Icons.timer, color: primaryColor, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: TextStyle(color: Color(0xFF4E4E4E), fontSize: 16, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 8),
          CustomSwitch(
            value: isSwitch,
            onChanged: onSwichted,
            inactiveColor: Colors.grey.shade400,
            thumbColor: Colors.white,
            activeColor: secondaryColor,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: Align(
              alignment: Alignment.centerRight,
              child: isSwitch? timePicker(context, time, onChanged) : Text('-', style: TextStyle(color: Colors.grey.shade400, fontSize: 18, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }
}