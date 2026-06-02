
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/detail_page/detail_widgets.dart';
import 'package:smtrack_admin/widgets/setting_page/app_setting/setting_sub_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationSetting extends StatefulWidget {
  final Probe probe;
  const NotificationSetting({super.key, required this.probe});

  @override
  State<NotificationSetting> createState() => _NotificationSettingState();
}

class _NotificationSettingState extends State<NotificationSetting> {
  void setValue() {
    context.read<ProbeSettingBloc>().add(SetValues(temEntryNoti: widget.probe.notiToNormal, isNotification: widget.probe.notiMobile, notiDelay: int.parse(widget.probe.notiDelay.toString()), notiRepeat: widget.probe.notiRepeat));
  }

  @override
  void initState() {
    setValue();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<String> mins = ["ส่งทันที", "5 นาที", "10 นาที", "15 นาที", "20 นาที", "25 นาที", "30 นาที"];
    return BlocBuilder<ProbeSettingBloc, ProbeSettingState>(
      builder: (context, state) {
        final isSendFirst = state.notiDelay == 0 || state.notiDelay == 1;
        final isRepeat = !(state.notiRepeat == 0 || state.notiRepeat == 1);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text('🔔 ตั้งค่าการแจ้งเตือน', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor)),
            const SizedBox(height: 10),

            buildSectionCard(
              title: 'การแจ้งเตือนหลัก',
              children: [
                buildRowSetting(icon: Icons.notifications_on_rounded, title: 'เปิดการแจ้งเตือน',
                  trailing: CustomSwitch(
                    value: state.isNotification,
                    onChanged: (value) => context.read<ProbeSettingBloc>().add(SetValues(isNotification: value)),
                    inactiveColor: Colors.grey.shade400,
                    thumbColor: Colors.white,
                    activeColor: secondaryColor,
                  ),
                ),
                const Divider(height: 24),
                buildRowSetting(icon: Icons.thermostat, title: 'แจ้งอุณหภูมิกลับเข้าช่วง',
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
              trailing: !isSendFirst? dropDownWidget(context, "${state.notiDelay} นาที", mins, (value) => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: value != "ส่งทันที"?  int.parse(value!.split(" ")[0]) : 0))) : null,
              children: [
                InkWell(borderRadius: BorderRadius.circular(8), onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: 0)), child: checkboxCustom("ส่งทันที", isSendFirst)),
                const SizedBox(height: 10),
                InkWell(borderRadius: BorderRadius.circular(8), onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiDelay: 5)), child: checkboxCustom("ส่งหลังจาก", !isSendFirst))
              ],
            ),
            const SizedBox(height: 12),

            buildSectionCard(
              title: 'แจ้งเตือนซ้ำ',
              trailing: isRepeat? dropDownWidget(context, "${state.notiRepeat} นาที", mins, (value) => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: value != "ส่งทันที"? int.parse(value!.split(" ")[0]) : 0))) : null,
              children: [
                InkWell(borderRadius: BorderRadius.circular(8), onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: 0)), child: checkboxCustom("ส่งครั้งเดียว", !isRepeat)),
                const SizedBox(height: 10),
                InkWell(borderRadius: BorderRadius.circular(8), onTap: () => context.read<ProbeSettingBloc>().add(SetValues(notiRepeat: 5)), child: checkboxCustom("ส่งทุกๆ", isRepeat)),
              ],
            ),
          ],
        );
      },
    );
  }

  // ── Dropdown Widget ──
  Widget dropDownWidget(BuildContext context, String value, List values, ValueChanged<String?>? function) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        focusColor: Colors.transparent,
        items: values.map((v) {
          return DropdownMenuItem<String>(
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