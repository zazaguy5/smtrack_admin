import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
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
  final api = Api.instance;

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
      return TimeOfDay(hour: int.parse(t.substring(0, 2)), minute: int.parse(t.substring(2, 4)));
    }

    final t1 = parseTime(p.firstTime);
    final t2 = parseTime(p.secondTime);
    final t3 = parseTime(p.thirdTime);

    context.read<ProbeSettingBloc>().add(SetValues(isDairyNoti: isDairyNoti, firstDay: p.firstDay, secondDay: p.secondDay, thirdDay: p.thirdDay, firstTime: t1, secondTime: t2, thirdTime: t3));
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
                      context.read<ProbeSettingBloc>().add(SetValues(isDairyNoti: value,
                        firstDay: value ? "ALL" : "MON",
                        secondDay: value ? "ALL" : "TUE",
                        thirdDay: value ? "ALL" : "WED"
                      ));
                    },
                    inactiveColor: Colors.grey.shade400,
                    thumbColor: Colors.white,
                    activeColor: secondaryColor,
                  ),
                ],
              ),
              children: [
                buildDayRow(context, label: 'วันแรก', day: state.firstDay, days: days, isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(firstDay: v)),
                ),
                const Divider(height: 20),
                buildDayRow(context, label: 'วันที่สอง', day: state.secondDay, days: days, isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(secondDay: v)),
                ),
                const Divider(height: 20),
                buildDayRow(context, label: 'วันที่สาม', day: state.thirdDay, days: days, isDairyNoti: isDairyNoti,
                  onChanged: (v) => context.read<ProbeSettingBloc>().add(SetValues(thirdDay: v)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            buildSectionCard(
              title: 'เวลาที่ส่งรีพอร์ต',
              children: [
                buildTimeRow(context, label: 'เวลาที่หนึ่ง', time: state.firstTime, isSwitch: firstTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(firstTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      firstTime = value;
                      if (kDebugMode) print("is First time: $firstTime");
                    });
                  },
                ),
                const Divider(height: 20),
                buildTimeRow(context, label: 'เวลาที่สอง',  time: state.secondTime, isSwitch: secondTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(secondTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      secondTime = value;
                      if (kDebugMode) print("is second time: $secondTime");
                    });
                  },
                ),
                const Divider(height: 20),
                buildTimeRow(context, label: 'เวลาที่สาม', time: state.thirdTime, isSwitch: thirdTime,
                  onChanged: (picked) => context.read<ProbeSettingBloc>().add(SetValues(thirdTime: picked)),
                  onSwichted: (value) {
                    setState(() {
                      thirdTime = value;
                      if (kDebugMode) print("is third time: $thirdTime");
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  showDialogConfirm(context, 'บันทึกข้อมูล', 'ท่านต้องการบันทึกข้อมูลหรือไม่?', () async {
                    Navigator.pop(context);
                    loadingWidget(context);
                
                    final payload = Probe(
                      notiToNormal: state.temEntryNoti,
                      notiMobile: state.isNotification,
                      notiDelay: state.notiDelay,
                      notiRepeat: state.notiRepeat,
                      firstDay: state.firstDay,
                      secondDay: state.secondDay,
                      thirdDay: state.thirdDay,
                      firstTime: state.firstTime != null? "${state.firstTime!.hour.toString().padLeft(2, '0')}${state.firstTime!.minute.toString().padLeft(2, '0')}" : "OFF",
                      secondTime: state.secondTime != null? "${state.secondTime!.hour.toString().padLeft(2, '0')}${state.secondTime!.minute.toString().padLeft(2, '0')}" : "OFF",
                      thirdTime: state.thirdTime != null? "${state.thirdTime!.hour.toString().padLeft(2, '0')}${state.thirdTime!.minute.toString().padLeft(2, '0')}" : "OFF",
                    );
                    try {
                      final result = await api.updateProbe(widget.probe.id!, payload);
                      if (result) {
                        if (context.mounted) {
                          Navigator.pop(context);
                          ShowSnackbar.snackbar(ContentType.success, "บันทึกข้อมูลสำเร็จ", "บันทึกข้อมูลสำเร็จ");
                        }
                      }
                    } on Exception catch (e) {
                      if (kDebugMode) print(e);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ShowSnackbar.snackbar(ContentType.failure, "เกิดข้อผิดพลาด", "ไม่สามารถบันทึกข้อมูลได้");
                      }
                    } finally {
                      if (context.mounted) Navigator.pop(context);
                    }
                  }, primaryColor, Color.fromRGBO(0, 191, 99, 1));
                },
                icon: const Icon(Icons.save, color: Colors.white, size: 25),
                label: Text('บันทึก', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: secondaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), elevation: 2)
              ),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}