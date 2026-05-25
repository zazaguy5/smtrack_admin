import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/pages/settings_page.dart';
import 'package:smtrack_admin/widgets/detail_page/wifi_form.dart';
import 'package:smtrack_admin/widgets/detail_page/device_detail.dart';

class DeviceDetailPage extends StatelessWidget {
  const DeviceDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = (ModalRoute.of(context)?.settings.arguments ?? <String, dynamic>{}) as Map;
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 69,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 30)
                        ),
                        const SizedBox(width: 10),
                        Text("รายละเอียดเครื่อง", style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage(serial: arguments['serial']))),
                      icon: Icon(Icons.settings, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
          
              Padding(
                padding: const EdgeInsetsGeometry.all(20), 
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DeviceDetail(device: arguments['device'], serial: arguments['serial']),
                    const SizedBox(height: 20),
                    Text("ตั้งค่า WIFI", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor1)),
                    const SizedBox(height: 10),
                    WifiForm(serial: arguments['serial']),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}