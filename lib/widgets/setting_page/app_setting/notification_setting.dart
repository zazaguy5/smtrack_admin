import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/detail_page/detail_widgets.dart';
import 'package:smtrack_admin/widgets/setting_page/app_setting/setting_sub_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationSetting extends StatefulWidget {
  final Probe probe;
  const NotificationSetting({super.key, required this.probe});

  @override
  State<NotificationSetting> createState() => _NotificationSettingState();
}

class _NotificationSettingState extends State<NotificationSetting> {
  Api api = Api();

  void setValue() {
    context.read<ProbeSettingBloc>().add(
      SetValues(
        temEntryNoti: widget.probe.notiToNormal,
        isNotification: widget.probe.notiMobile,
        notiDelay: int.parse(widget.probe.notiDelay.toString()),
        notiRepeat: widget.probe.notiRepeat,
      ),
    );
  }

  @override
  void initState() {
    setValue();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<int> mins = [0, 5, 10, 15, 20, 25, 30];
    return BlocBuilder<ProbeSettingBloc, ProbeSettingState>(
      builder: (context, state) {
        final isSendFirst = state.notiDelay == 0 || state.notiDelay == 1;
        final isRepeat = !(state.notiRepeat == 0 || state.notiRepeat == 1);
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '🔔 ตั้งค่าการแจ้งเตือน',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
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
                    }
                  },
                  icon: const Icon(Icons.save, color: Colors.white, size: 22),
                  label: Text('บันทึก', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    elevation: 2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            buildSectionCard(
              title: 'การแจ้งเตือนหลัก',
              children: [
                buildRowSetting(
                  icon: Icons.notifications_on_rounded,
                  title: 'เปิดการแจ้งเตือน',
                  trailing: CustomSwitch(
                    value: state.isNotification,
                    onChanged: (value) => context.read<ProbeSettingBloc>().add(SetValues(isNotification: value)),
                    inactiveColor: Colors.grey.shade400,
                    thumbColor: Colors.white,
                    activeColor: secondaryColor,
                  ),
                ),
                const Divider(height: 24),
                buildRowSetting(
                  icon: Icons.thermostat,
                  title: 'แจ้งอุณหภูมิกลับเข้าช่วง',
                  trailing: CustomSwitch(
                    value: state.temEntryNoti,
                    onChanged: (value) => context.read<ProbeSettingBloc>().add(SetValues(temEntryNoti: value)),
                    inactiveColor: Colors.grey.shade400,
                    thumbColor: Colors.white,
                    activeColor: secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            buildSectionCard(
              title: 'หน่วงการแจ้งเตือนครั้งแรก',
              trailing: !isSendFirst? dropDownWidget(
                context,
                int.parse(state.notiDelay.toString()),
                mins,
                (value) => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: value)),
              ) : null,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: 0)),
                  child: checkboxCustom("ส่งทันที", isSendFirst),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: 5)),
                  child: checkboxCustom("ส่งหลังจาก", !isSendFirst),
                )
              ],
            ),
            const SizedBox(height: 12),

            buildSectionCard(
              title: 'แจ้งเตือนซ้ำ',
              trailing: isRepeat? dropDownWidget(
                context,
                state.notiRepeat,
                mins,
                (value) => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: value)),
              ) : null,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: 0)),
                  child: checkboxCustom("ส่งครั้งเดียว", !isRepeat),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: 5)),
                  child: checkboxCustom("ส่งทุกๆ", isRepeat),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // ── Dropdown Widget ──
  Widget dropDownWidget(BuildContext context, int value, List values, ValueChanged<int?>? function) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<int>(
        value: value,
        isDense: true,
        focusColor: Colors.transparent,
        items: values.map((v) {
          return DropdownMenuItem<int>(
            value: v,
            child: Text(v.toString(), style: TextStyle(color: primaryColor, fontWeight: FontWeight.w500)),
          );
        }).toList(),
        onChanged: function,
        dropdownColor: Colors.white,
        icon: Icon(Icons.arrow_drop_down_outlined, color: primaryColor, size: 25),
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}