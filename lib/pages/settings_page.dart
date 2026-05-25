import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smtrack_admin/bloc/probe/probe_setting_bloc.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/appbar_custom.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/setting_page/adjust_value_widget.dart';
import 'package:smtrack_admin/widgets/setting_page/app_setting/notification_setting.dart';
import 'package:smtrack_admin/widgets/setting_page/app_setting/report_setting.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:smtrack_admin/widgets/tab_item.dart';

class SettingsPage extends StatefulWidget {
  final String? serial;
  const SettingsPage({super.key, this.serial});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isSetting = true;
  final api = Api();
  late Future _future;

  @override
  void initState() {
    super.initState();
    _future = api.getDeviceById(widget.serial!);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProbeSettingBloc(),
      child: Scaffold(
        body: FutureBuilder(
          future: _future, 
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ShowSnackbar.snackbar(ContentType.failure, "ผิดพลาด", "ไม่สามารถโหลดข้อมูลได้");
                Navigator.pop(context);
              });
      
              return const SizedBox();
            }
      
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
      
            if (!snapshot.hasData) {
              return Center(child: Text("ไม่มีข้อมูล"));
            }
      
            final probes = snapshot.data!.probe!.map((p) => Probe(
              id: p.id,
              sn: p.sn,
              firstDay: p.firstDay, firstTime: p.firstTime,
              secondDay: p.secondDay, secondTime: p.secondTime,
              thirdDay: p.thirdDay, thirdTime: p.thirdTime,
              humiAdj: p.humiAdj, humiMax: p.humiMax, humiMin: p.humiMin,
              tempAdj: p.tempAdj, tempMax: p.tempMax, tempMin: p.tempMin,
              notiDelay: p.notiDelay, notiMobile: p.notiMobile,
              notiRepeat: p.notiRepeat, notiToNormal: p.notiToNormal,
            )).toList();
            final tabs = snapshot.data!.probe!.map((p) => (TabItem(title: '${p.name}'))).toList();
            List<Widget> tabview = probes.map<Widget>((probe) => Column(
              children: [
                Expanded(
                  child: Container(
                    color: Colors.white,
                    child: ListView(
                      padding: const EdgeInsets.only(left: 20,right: 20),
                      children: isSetting ? [
                        AdjustValueWidget(probe: probe, serial: probe.sn),
                      ] : [ NotificationSetting(probe: probe), ReportSetting(probe: probe) ],
                    ),
                  )
                ),
              ],
            )).toList();
      
            return SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppbarCustom(title: "ตั้งค่าโพรบ"),
                
                  Padding(
                    padding: const EdgeInsetsGeometry.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(166, 166, 166, 1),
                            borderRadius: BorderRadius.circular(20)
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildOption("ปรับค่า", isSetting, context, () => setState(() => isSetting = true)),
                              buildOption("ตั้งค่าแอป", !isSetting, context, () => setState(() => isSetting = false)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      
                  Expanded(
                    child:
                      DefaultTabController(
                        length: tabs.length, 
                        child: Column(
                          children: [
                            Container(
                              height: 40,
                              decoration: BoxDecoration(color: Colors.green.shade100),
                              child: TabBar(
                                indicatorSize: TabBarIndicatorSize.tab,
                                dividerColor: Colors.transparent,
                                indicator: BoxDecoration(color: Color.fromRGBO(56, 179, 136, 1)),
                                labelColor: Colors.white,
                                unselectedLabelColor: const Color.fromARGB(255, 94, 94, 94),
                                labelStyle: TextStyle(fontSize: 16),
                                tabs: tabs.map<Widget>((t) => Tab(text: t.title)).toList(),
                              ),
                            ),
                            Expanded(child: TabBarView(children: tabview)),
                          ],
                        ),
                      ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}