import 'package:awesome_snackbar_content/awesome_snackbar_content.dart' show ContentType;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:smtrack_admin/const_value.dart';
import 'package:smtrack_admin/models/devices.dart';
import 'package:smtrack_admin/utils/api.dart';
import 'package:smtrack_admin/utils/snackbar.dart';
import 'package:smtrack_admin/widgets/default_widget.dart';
import 'package:smtrack_admin/widgets/detail_page/detail_widgets.dart';
import 'package:smtrack_admin/widgets/search_dropdown.dart';
import 'package:wifi_scan/wifi_scan.dart';

class WifiForm extends StatefulWidget {
  final String serial;
  const WifiForm({super.key, required this.serial});

  @override
  State<WifiForm> createState() => _WifiFormState();
}

class _WifiFormState extends State<WifiForm> {
  bool isShowPass = true;
  final formKey = GlobalKey<FormState>();
  TextEditingController ssIdController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  FocusNode passFocus = FocusNode();
  TextEditingController ipController = TextEditingController();
  TextEditingController subNetController = TextEditingController();
  TextEditingController macAddressController = TextEditingController();
  TextEditingController gatewayController = TextEditingController();
  TextEditingController dnsController = TextEditingController();
  bool isDHCP = true;
  final api = Api.instance;
  late Future _future;

  List<String> wifiList = [];
  bool isScanning = false;

  Future<void> scanWIFI() async {
    setState(() => isScanning = true );

    // เช็ค Permission Wifi Scanning
    final wifiPermission = await WiFiScan.instance.canStartScan(askPermissions: true);

    if (wifiPermission != CanStartScan.yes) {
      final canGet = await WiFiScan.instance.canGetScannedResults(askPermissions: true);
      if (canGet == CanGetScannedResults.yes) {
        final cached = await WiFiScan.instance.getScannedResults();
        _applyResults(cached);
      } else {
        setState(() => isScanning = false);
      }
      return;
    }

    await WiFiScan.instance.startScan();
    final result = await WiFiScan.instance.getScannedResults();
    _applyResults(result);
  }

  void _applyResults(List<WiFiAccessPoint> result) {
  final seen = <String>{};
  setState(() {
    wifiList = result
      .where((w) => w.ssid.isNotEmpty)
      .where((w) => seen.add(w.ssid))
      .map((w) => w.ssid) 
      .toList()
    ..sort(); 
    isScanning = false;
  });
}

  IconData signalIcon(int level) {
    if (level >= -50) return Icons.signal_wifi_4_bar;
    if (level >= -60) return Icons.network_wifi_3_bar;
    if (level >= -70) return Icons.network_wifi_2_bar;
    return Icons.network_wifi_1_bar;
  }

  //  ------------- ฟังก์ชั่นกดแสดงรหัสผ่าน ------------
  void togglePassword() {
    setState(() {
      isShowPass = !isShowPass;
      // เช็คถ้ายังกดอยู่กับช่องใส่รหัสผ่านจะไม่ทำอะไร
      if (passFocus.hasPrimaryFocus) return;
      // ป้องกันการกดปุ่มก่อนเวลา
      passFocus.canRequestFocus = false;
    });
  }

  @override
  void initState() {
    super.initState();
     _future = api.getDeviceConfig(widget.serial).then((data) {
      setState(() {
        isDHCP = data!.config!.dhcp ?? true;
      });
      ssIdController.text = data!.config!.ssid ?? "";
      passwordController.text = data.config!.password ?? "";
      ipController.text = data.config!.ip ?? "";
      subNetController.text = data.config!.subnet ?? "";
      macAddressController.text = data.config!.mac ?? "";
      gatewayController.text = data.config!.gateway ?? "";
      dnsController.text = data.config!.dns ?? "";
      return data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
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

        return Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () => setState(() {
                      isDHCP = true;
                      // สั่งรีเซ็ตล้างค่าข้อความ Error ทั้งหมดใน Form
                      formKey.currentState?.reset();
                    }),
                    child: checkboxCustom("DHCP", isDHCP)
                  ),
                  InkWell(
                    onTap: () => setState(() {
                      isDHCP = false;
                      // สั่งรีเซ็ตล้างค่าข้อความ Error ทั้งหมดใน Form
                      formKey.currentState?.reset();
                    }),
                    child: checkboxCustom("Manual", !isDHCP),
                  )
                ],
              ),
              const SizedBox(height: 10),
        
              Text('SSID', style: TextStyle(fontSize: 20, color: Colors.black54, fontWeight: FontWeight.w600)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: wifiList.isEmpty? 
                     TextFormField(
                      controller: ssIdController,
                      validator: (v) => v!.isEmpty? 'กรุณากรอกข้อมูล' : null,
                      decoration: decorationTxtField()
                     ) : CustomSearchDropdown(
                      items: wifiList,
                      selectedItem: wifiList.any((w) => w == ssIdController.text)? ssIdController.text : wifiList.first,
                      menuHeight: 400,
                      backgroundColor: Colors.white,
                      textColor: Colors.black,
                      textStyle: TextStyle(fontSize: 14, color: Colors.black),
                      labelStyle: TextStyle(fontSize: 14, color: Colors.black),
                      getDisplayText: (w) => w!,
                      getValue: (w) => w,
                      onChanged: (v) => setState(() => ssIdController.text = v.toString()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isScanning? null : scanWIFI, 
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: isScanning? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) :  const Icon(Icons.wifi_find_rounded, color: Colors.white)
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              
              Text('WiFi Password', style: TextStyle(fontSize: 20, color: Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                controller: passwordController,
                obscureText: isShowPass,
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 8),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: const Color.fromARGB(255, 66, 64, 68)), borderRadius: BorderRadius.circular(15)),
                  focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: const Color.fromARGB(255, 143, 200, 247)), borderRadius: BorderRadius.circular(15)),
                  disabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color.fromRGBO(212, 212, 212, 1)), borderRadius: BorderRadius.circular(15)),
                  suffixIcon: GestureDetector(
                    onTap: togglePassword,
                    child: isShowPass ? Icon(Icons.visibility) : Icon(Icons.visibility_off),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              
              Text('IP Device', style: TextStyle(fontSize: 20, color: isDHCP ? Colors.black26 : Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                enabled: !isDHCP,
                controller: ipController,
                validator: (value) {
                  if (isDHCP) return null;
                  if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
                  return null;
                },
                decoration: decorationTxtField(),
              ),
              const SizedBox(height: 5),
              
              Text('Subnet', style: TextStyle(fontSize: 20, color: isDHCP ? Colors.black26 : Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                enabled: !isDHCP,
                controller: subNetController,
                validator: (value) {
                  if (isDHCP) return null;
                  if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
                  return null;
                },
                decoration: decorationTxtField(),
              ),
              const SizedBox(height: 5),
              
              Text('Mac Address', style: TextStyle(fontSize: 20, color: isDHCP ? Colors.black26 : Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                enabled: !isDHCP,
                controller: macAddressController,
                validator: (value) {
                  if (isDHCP) return null;
                  if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
                  return null;
                },
                decoration: decorationTxtField(),
              ),
              const SizedBox(height: 5),
              
              Text('GateWay', style: TextStyle(fontSize: 20, color: isDHCP ? Colors.black26 : Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                enabled: !isDHCP,
                controller: gatewayController,
                validator: (value) {
                  if (isDHCP) return null;
                  if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
                  return null;
                },
                decoration: decorationTxtField(),
              ),
              const SizedBox(height: 5),
              
              Text('DNS', style: TextStyle(fontSize: 20, color: isDHCP ? Colors.black26 : Colors.black54, fontWeight: FontWeight.w600)),
              TextFormField(
                enabled: !isDHCP,
                controller: dnsController,
                validator: (value) {
                  if (isDHCP) return null;
                  if (value == null || value.isEmpty) return 'กรุณากรอกข้อมูล';
                  return null;
                },
                decoration: decorationTxtField(),
              ),
        
              const SizedBox(height: 20),
              InkWell(
                onTap: () async {
                  showDialogConfirm(context, 'บันทึกข้อมูล', 'ท่านต้องการบันทึกข้อมูลหรือไม่?', () async {
                    loadingWidget(context);
                    if (formKey.currentState!.validate()) {
                      if (kDebugMode) {
                        print('Wifi name is: ${ssIdController.text}');
                        print('Wifi Password: ${passwordController.text}');
                        print('Machine IP: ${ipController.text}');
                        print('Subnet: ${subNetController.text}');
                        print('Macaddress: ${macAddressController.text}');
                        print('Gateway: ${gatewayController.text}');
                        print('DNS: ${dnsController.text}');
                      }
                      
                      final payload = isDHCP? Config(
                        ssid: ssIdController.text,
                        password: passwordController.text,
                        ip: ipController.text,
                        subnet: subNetController.text,
                        mac: macAddressController.text,
                        gateway: gatewayController.text,
                        dns: dnsController.text,
                        dhcp: isDHCP
                      ) : Config(
                        ssid: ssIdController.text,
                        password: passwordController.text
                      );
                      try {
                        final result = await api.updateDeviceConfig(widget.serial, payload);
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
                    } else {
                      Navigator.pop(context);
                    }
                  }, primaryColor, Color.fromRGBO(0, 191, 99, 1));
                },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(color: Color.fromRGBO(0, 191, 99, 1), borderRadius: BorderRadius.circular(15)),
                  child: Center(child: Text("บันทึก", style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold))),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}